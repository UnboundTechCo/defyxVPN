# In-app support chat: plan

Status as of 2026-12-16: step 0 is done (the Support button, below). Steps 1 to 5 are the plan.

## Goal

People write to support from inside the DefyxVPN app, and the AI assistant recognizes them like it does in the Telegram bot: their orders, payments and tickets. Staff answer from the support group or the admin panel. The answer comes back in the app.

## What exists already

- **Telegram bot chat** (market-bot, market-backend `support-conversation`): each message goes to the staff support group. The assistant drafts an answer using the user's account. Staff press Send. The draft can offer a ticket. See market-backend `docs/ASSISTANT_USER_CONTEXT.md`.
- **Tickets on the market website** (market-backend `ticket`): a new ticket and each customer reply get the same kind of draft in the support group, under the ticket notice. Pressing "Send to customer" posts the draft as the support team's answer on the ticket (`TicketDraftService`, `POST /telegram/support/tickets/:ticketId/replies`).
- **The Support button in the app** (this repo, step 0): Quick menu → Support opens `https://market.defyxvpn.com/customer/tickets/create` in the browser. If the visitor is logged out, the website asks them to log in and then opens the form again (market-web `src/router/after-login.tsx`). The browser is used, not the in-app web view, because Google sign-in refuses embedded web views. The entry point is `lib/features/support/application/open_support.dart`. Step 3 changes only that file.
- **App login to the market backend** (this repo, `features/premium`): customer JWTs from email/password, email code and device guest logins. They're stored under `premiumTokenKey`, and `premiumApiProvider` sends them.
- **Backend logins.** Every method resolves to one `customer` row:
  - `customer/login` (email and password);
  - `customer/login-by-code`;
  - `customer/google/*`;
  - `customer/apple/login`;
  - the device guests `customer/{apple,android,windows,linux}/guest`.

  A Telegram account can be merged into a web customer (`customer-telegram-merge.service.ts`).

## Who the assistant recognizes

**The logged-in customer, however they logged in.** `SupportAccountService.forCustomer(customerId)` builds the account the assistant sees. It includes:
- the customer's orders, payments and tickets;
- the bot wallet and Telegram payments as well, when the account is linked to a Telegram id.

**More than one login method:**
- Methods that lead to the same customer (the same email, or a merged Telegram account) are recognized together.
- Two separate customers, for example a device guest and a separate email account, are not joined automatically, because nothing proves they are the same person. Step 4 lets the user link them.

## Steps

### 1. Backend: an app channel for the support chat (market-backend)

- Add `'app'` to `SupportChannel` in `support-conversation.service.ts`. Today it is `'bot' | 'miniapp'`.
- Key the conversation by customer.
  - `support_chat_message.telegramId` is `text`. Store `customer:<id>` for app conversations, or add a nullable `customerId` column; the column is cleaner, and its migration must be added with `git add -f`.
  - Use `accounts.forCustomer(customerId)` for the draft instead of `snapshot(telegramId)`.
- Routes for the logged-in customer (`@Roles(UserRoles.Customer)`, `CustomUseGuards`). The id comes from the JWT, never from the path.
  - `POST /support/chat/messages { requestId, message }`: forwards to the support group and drafts. It is idempotent per `requestId`, as in the bot.
  - `GET /support/chat/messages?after=<id>`: the conversation, oldest first, for polling.
- Staff answers:
  - Today, Send under a draft calls `POST /telegram/support/:telegramId/replies`. App conversations need the same for a customer, for example `POST /telegram/support/customers/:customerId/replies`.
  - The bot's `ai_send` handler has to tell the two apart. Use a new prefix, as `ai_tsend` does for tickets.
- Opening a ticket from the chat: reuse `SupportTicketService.open`, keyed by customer.
- Tests, plus the route-access snapshot (`yarn jest src/testing -u`).

### 2. Notify the app of answers

- **First version: polling.** While the chat screen is open, every 5 to 10 seconds, plus once when it opens. There's no new infrastructure.
- **Later: push.** The app already uses Firebase. Store the device's FCM token on the login device, then send "Support answered" when staff reply. This needs a decision on consent and on what the notification shows (no message text on the lock screen).

### 3. App: the chat screen (this repo)

- `lib/features/support/` laid out like the other features:
  - `data/support_api.dart`: the two routes above, with the token from `premiumApiProvider`;
  - `application/support_chat_provider.dart`: messages, sending, polling, retry;
  - `presentation/support_chat_screen.dart`: message list, input, a "sending / sent / failed" state per message, and the "Open a ticket" button when an answer offers one.
- `SupportEntry.open` opens the chat screen when the user is logged in. When they aren't, it offers the existing premium login, or a guest login so they can write at once.
- Strings in `lib/l10n/app_{en,fa,ru,zh}.arb`, then `flutter gen-l10n`.
- TV: the screen needs focus order and a usable input, or TV keeps the web ticket form (`TvSupport.isTv`).
- Tests: provider tests with a fake API, plus a widget test for the screen.

### 4. Linking login methods (optional, later)

- In the app's account screen: "Link Telegram" (the backend's merge exists), and "Add email to this guest account" so that a guest's history moves to the email account.
- The assistant then sees everything under one customer, with no change to the support code.

### 5. Admin panel (market-web)

- Show the chat transcript and the account summary (the 👤 line staff see in Telegram) next to tickets.
- Optional: answer app chats from the panel as well as from the support group.

## Order and size

| Step | Repo | Size |
|---|---|---|
| 1 | market-backend | 1 to 2 days, including tests |
| 2 | market-backend and app | polling with step 3; push later |
| 3 | defyxVPN | 2 to 3 days |
| 4 | defyxVPN and market-backend | later |
| 5 | market-web | 1 day |

Do 1 and 3 together behind a remote flag (`flowline` settings), so the button can switch between the web form and the chat without an app release.

## Open decisions

- Should the chat be available to logged-out users through an automatic guest login, or only to logged-in users?
- Should staff also answer app chats in the admin panel, or only in the support group?
- Push notifications: when, and what they may show.
