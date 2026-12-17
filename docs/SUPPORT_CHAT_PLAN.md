# In-app support chat: Defyx Assistant

Status as of 2026-12-17: **built.** The app part is this branch; the backend part is market-backend #98 (`docs/SUPPORT_APP_CHAT.md` there).

## What the user sees

- **The Assistant button.** On the home screen, a round see-through glass button with a sparkle floats over the nav bar's info button (Figma: Defyx, "NavMenu v2 - AI Assistant"). It opens the chat in its place, on a card of see-through glass over the home screen: white text, the Defyx robot beside the assistant's messages, the user's messages in white bubbles. Each message runs in its own text's direction, so an English answer reads right in the Persian app. A tap beside the card, Back, Escape or another tab closes it. The Support item in the quick menu opens the same chat from any tab.
- **"Do you need any help?"** A hint beside the button shows for a few seconds once a run until the user first opens the chat, and whenever a connection fails. Tapping it opens the chat.
- **Room on the home screen.** The ad box ends above the button, as nothing may cover an ad. The next-config slider ends beside it. The button shows in every connection state.
- **On TV,** there's no Assistant button, and Support opens the ticket form on the website (typing with a remote is hard).
- **Answers.** The chat opens with the assistant's greeting. The user writes a question, the assistant shows as typing, and its answer appears. Under the newest answer are two buttons: **Solved** and **Not solved, open a ticket**. A line under the text field says the answers are written by AI, can be wrong, and that we can't take responsibility for them.
- **Replies the user doesn't see.** When the backend holds a reply (it needs a person), or the assistant is busy or fails, the chat says so in the user's language and offers **Open a ticket**.
- **Tickets are for Premium users.** Once the user has asked something, an **Open a ticket** chip over the text field opens a ticket about the latest question in the chat (the server needs a question to open one about). Users without Premium (no Premium connection method; one from a donated plan, `kind: gift`, doesn't count, as on the server) see **Get Premium** in place of every ticket chip, which opens the Premium screen, and the chat's texts don't tell them to open a ticket. The website's ticket form, offered when the chat can't start or is switched off, is for Premium users too. The backend checks Premium as well, with the same rule for the website's form, the bot and the Mini App (market-backend docs/SUPPORT_ACCESS.md): a new ticket from a user without it gets 403 `PREMIUM_REQUIRED`, and the app says "Tickets are for Premium users".
- **After a ticket is opened,** a banner says the support team has it. New messages go to the ticket, and the team's answers appear in the chat. Once staff close the ticket, questions go to the assistant again.

## Owner decisions (2026-12-17)

- **Direct when safe.** The backend shows a reply at once only when the assistant didn't escalate, raised no warning, and is at least 0.75 sure. That threshold is a setting.
- **Everyone can chat.** A user who isn't signed in gets the device's guest account when the chat opens (`Register.guestModeLogin`).
- **Staff see only tickets.** Chats are stored by the backend. Staff see one only when the user opens a ticket from it, with the conversation as its first message.

## How it works

- `lib/features/support/`:
  - `domain/assistant_chat.dart`: the chat as the backend returns it.
  - `data/assistant_chat_api.dart`: `GET /support/assistant`, `POST …/messages`, `POST …/messages/:id/feedback` and `POST …/tickets`, with the customer token the premium API uses.
  - `application/assistant_chat_provider.dart`: loads the chat and keeps messages in an outbox while they're being sent. It polls while the chat is open: every 3 s while the assistant answers, otherwise every 10 s. It stops when the chat closes.
  - `application/assistant_panel.dart`: whether the chat is open, and whether this install ever opened it.
  - `presentation/assistant_layer.dart`: the button, the hint and the chat card. The app shell puts it over the screens and under the nav bar.
  - `presentation/assistant_chat_panel.dart` and `widgets/`: the chat card.
- **Switched off.** The server setting "Chat in the app" (Server settings → Defyx Assistant chat) switches the chat off without an app release. The chat then shows "Open the ticket form" (`SupportEntry.openForm`) to Premium users, and "Get Premium" to others.
- **Strings.** The chat's text is in `lib/l10n/app_{en,fa,ru,zh}.arb`, under keys starting with `assistant`.

## Later

- **Push notifications** when staff answer a ticket. These need a decision on consent and on what the notification shows (no message text on the lock screen).
- **Linking login methods,** so a guest's chat history moves with the user to their email account.
- **The admin panel (market-web)** could show the account summary next to tickets opened from the chat.
