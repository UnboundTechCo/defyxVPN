# In-app support chat: Defyx Assistant

Status as of 2026-12-28: **live**, in the app since 6.9.0 (2026-12-25). 6.6.2 already had it, switched off (`lib/core/config/app_features.dart`). The backend part is described in market-backend, `docs/SUPPORT_APP_CHAT.md`.

## What the user sees

- **The Assistant button.** On the home screen, a round see-through glass button with a sparkle floats over the nav bar's info button (Figma: Defyx, "NavMenu v2 - AI Assistant"). It opens the chat in its place, on a card of see-through glass over the home screen: white text, the Defyx robot beside the assistant's messages, the user's messages in white bubbles. Each message runs in its own text's direction, so an English answer reads right in the Persian app. A tap beside the card, Back, Escape or another tab closes it. The Support item in the quick menu opens the same chat from any tab.
- **"Do you need any help?"** A hint beside the button shows for a few seconds once a run until the user first opens the chat, and whenever a connection fails. Tapping it opens the chat.
- **Room on the home screen.** The ad box ends above the button, as nothing may cover an ad. The next-config slider ends beside it. The button shows in every connection state.
- **On TV,** there's no Assistant button, and Support opens the ticket form on the website (typing with a remote is hard).
- **Answers.** The chat opens with the assistant's greeting. The user writes a question, the assistant shows as typing, and its answer appears. Under the newest answer are two buttons: **Solved** and **Not solved, open a ticket**. A line under the text field says the answers are written by AI, can be wrong, and that we can't take responsibility for them.
- **The support form (2026-12-26).** Many short messages ("hi", "doesn't work") kept support busy, so the chat no longer starts with an empty text field. It asks for the topic, then the topic's quick questions one at a time (this device is picked already, unless "Share account & device info" is off), then for one message with everything. Three steps stay in view under the chat, with the current one lit: **1. Write everything, 2. Press "Send", 3. Wait for the answer.** While an answer is on its way there is no text field. Text that isn't sent says "Not sent yet" and is still there when the chat opens again. See "Whose turn it is" below.
- **Replies the user doesn't see.** When the backend holds a reply (it needs a person), or the assistant is busy or fails, the chat says so in the user's language and offers **Open a ticket**.
- **Tickets are for Premium users.** Once the user has asked something, an **Open a ticket** chip over the text field opens a ticket about the latest question in the chat (the server needs a question to open one about). Users without Premium (no Premium connection method; one from a donated plan, `kind: gift`, doesn't count, as on the server) see **Get Premium** in place of every ticket chip, which opens the Premium screen, and the chat's texts don't tell them to open a ticket. The website's ticket form, offered when the chat can't start or is switched off, is for Premium users too. The backend checks Premium as well, with the same rule for the website's form, the bot and the Mini App (market-backend docs/SUPPORT_ACCESS.md): a new ticket from a user without it gets 403 `PREMIUM_REQUIRED`, and the app says "Tickets are for Premium users".
- **A ticket carries the app's settings (2026-12-29).** Support staff see them without asking: kill switch, deep scan, split tunnel, the connection methods that are on in their order, the built-in ones that are off, and the language. The ticket dialog says so. They go by default, unless "Share account & device info" is off in Settings. Apps, websites and addresses of split tunneling are only counted. Premium, Market and reward methods are named by kind and country only, and methods from an imported file are not named at all. The app's logs still go only when the user ticks them.
- **After a ticket is opened,** the question goes to the support team as it was written, and a banner says the user now waits for their answer. "I forgot something" adds one message, once. When the team answers, the user can write one message or press **Solved**. A person has one open support ticket: one sent from the website, the bot or the Mini App shows here too. Once the ticket is closed, questions go to the assistant again.

## Whose turn it is

`chatTurnOf` in `domain/chat_turn.dart` decides what the foot of the chat shows:

| Turn | When | What the user can do |
|---|---|---|
| `ask` | nothing asked yet, or "New question" | fill in the form |
| `wait` | the question is sent | nothing: no text field |
| `followUp` | the assistant answered | one more message, "Solved", or a ticket |
| `forwarded` | support has the question, without a ticket | "New question" |
| `done` | solved, the ticket is closed, or the last message is over 12 hours old | "New question" |
| `ticketWait` | the ticket is with support | "I forgot something", once |
| `ticketReply` | support answered the ticket | one message, or "Solved" |
| `open` | the server has no form, or it is switched off (`SUPPORT_FORM_APP`); a ticket from before the form | the chat as it was: a text field, always |

The server enforces the turns (market-backend `docs/SUPPORT_FORM.md`). It also sends the form's topics, questions and labels, so a new one needs no app release.

## Owner decisions (2026-12-17)

- **Direct when safe.** The backend shows a reply at once only when the assistant didn't escalate, raised no warning, and is at least 0.75 sure. That threshold is a setting.
- **Everyone can chat.** A user who isn't signed in gets the device's guest account when the chat opens (`Register.guestModeLogin`).
- **Staff see only tickets.** Chats are stored by the backend. Staff see one only when the user opens a ticket from it, with the conversation as its first message. *Changed on 2026-12-26:* when the assistant's reply to a Premium user, or to someone who paid in the last 30 days, is held back, staff get that question too (`forwarded` above).

## How it works

- `lib/features/support/`:
  - `domain/assistant_chat.dart`: the chat as the backend returns it.
  - `data/assistant_chat_api.dart`: `GET /support/assistant`, `POST …/messages`, `POST …/messages/:id/feedback` and `POST …/tickets`, with the customer token the premium API uses.
  - `application/assistant_chat_provider.dart`: loads the chat and keeps messages in an outbox while they're being sent. It polls while the chat is open: every 3 s while the assistant answers, otherwise every 10 s. It stops when the chat closes.
  - `domain/support_desk.dart`, `data/support_desk_api.dart`, `application/support_desk_provider.dart`: the support form and the open ticket, from `/support/desk?channel=app`. Without them (an older server, no connection) the chat stays the open conversation.
  - `domain/ticket_settings.dart`, `application/ticket_settings_provider.dart`: the app's settings in words, for a ticket.
  - `application/support_draft_provider.dart`: what the user has picked and written but not sent, in memory only.
  - `application/assistant_panel.dart`: whether the chat is open, and whether this install ever opened it.
  - `presentation/assistant_layer.dart`: the button, the hint and the chat card. The app shell puts it over the screens and under the nav bar.
  - `presentation/assistant_chat_panel.dart` and `widgets/`: the chat card.
- **Switched off.** The server setting "Chat in the app" (admin panel: Support → Support settings) switches the chat off without an app release. The chat then shows "Open the ticket form" (`SupportEntry.openForm`) to Premium users, and "Get Premium" to others.
- **Strings.** The chat's text is in `lib/l10n/app_{en,fa,ru,zh}.arb`, under keys starting with `assistant` and `supportForm`.

## Later

- **Push notifications** when staff answer a ticket. These need a decision on consent and on what the notification shows (no message text on the lock screen).
- **Linking login methods,** so a guest's chat history moves with the user to their email account.
- **The admin panel (market-web)** could show the account summary next to tickets opened from the chat.
