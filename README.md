# Kolspeak — Hebrew Phone Calls for AI Agents (MCP Server & REST API)

[![Official MCP Registry](https://img.shields.io/badge/Official%20MCP%20Registry-io.github.kolspeak%2Fkolspeak-blue)](https://registry.modelcontextprotocol.io/?q=io.github.kolspeak%2Fkolspeak)
[![Glama](https://glama.ai/mcp/connectors/io.github.kolspeak/kolspeak/badges/score.svg)](https://glama.ai/mcp/connectors/io.github.kolspeak/kolspeak)
[![Listed on mcpservers.org](https://mcpservers.org/badge.svg)](https://mcpservers.org/servers/kolspeak/kolspeak-mcp)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**Kolspeak is a remote MCP server for outbound phone calls in natural spoken Israeli Hebrew**, with automatic fallback to English when the person answers in English or asks for it. AI agents use it to call Israeli businesses, restaurants, clinics, and people, navigate Hebrew or English phone menus (IVR) with touch-tone keys, and present either a Kolspeak-provided number or the user's own verified caller ID. Connect over Streamable HTTP with OAuth 2.1 at `https://kolspeak.com/mcp` — no API key required.

Send a destination, an objective, and a Hebrew opening line. Get back status, transcript, summary, outcome, and cost.

Works with **Muse**, **Grok Bot**, **Instinct**, **Duet**, **Dots**, **Claude**, **ChatGPT**, **Cursor**, and any MCP-compatible client or REST app.

- **Website:** [kolspeak.com](https://kolspeak.com)
- **Remote MCP:** `https://kolspeak.com/mcp` (Streamable HTTP, OAuth 2.1 — no API key required)
- **REST API:** `https://kolspeak.com/v1`
- **MCP setup guide:** [MCP Hebrew phone calls](https://kolspeak.com/mcp-hebrew-phone-calls) · [שיחות טלפון בעברית עם MCP](https://kolspeak.com/he/mcp-hebrew-phone-calls)
- **Contact:** [hello@kolspeak.com](mailto:hello@kolspeak.com) · [support@kolspeak.com](mailto:support@kolspeak.com)

## Why Kolspeak

- **Natural spoken Israeli Hebrew**, with seamless switching to English if the callee speaks or requests English.
- **IVR navigation:** during a live call, the voice agent listens to Hebrew or English phone menus and presses the right touch-tone keys (0–9, `*`, `#`) based on the call objective. Optionally add a routing hint in `objective`, for example `אם עונה תפריט קולי, הקש 2 לשירות לקוחות`. Keypresses appear in the transcript as assistant turns whose text begins with `[DTMF]`.
- **Remote MCP server** at `https://kolspeak.com/mcp`. **Recommended:** connect with **OAuth 2.1** — no API key needed. `Authorization: Bearer ks_live_...` API keys remain available for REST or clients without MCP OAuth.
- **3 free calls (up to 2 minutes (120s) for standard calls, or 3 minutes (180s) for Israeli `1-800`/`1-700`/`1-599` business/IVR lines) — no credit card required** (for verified accounts; Sign in with Google or email verification).
- **`$0.09/min` USD while waiting on hold / IVR** (before a live human answers), **`$0.25/min` USD for active conversation** once a human answers. Prepaid pay-as-you-go, 1-minute minimum, rounded up to whole minutes. **`$5` minimum top-up. No subscription. Credits never expire.**
- **Caller ID:** use a Kolspeak-provided `+972` number with no setup, or verify your own `+972` Israeli number and use it as `caller_id` at **no extra cost**.
- **Paid calls up to 60 minutes** (`max_duration_seconds` up to 3600), billed through rolling credit leases. While a paid call is still in an IVR or on hold, a **"keep waiting?" check-in** happens every 10 minutes: `wait_for_call` returns `checkpoint: "awaiting_continue_confirmation"`, and the agent asks the user, then calls `continue_call` (optionally with `allow_long_wait: true` to skip further check-ins for the rest of that call). Pass `allow_long_wait: true` on `place_call` to skip check-ins from the start.
- **Hebrew voices:** default male voice **Amit**, default female voice **Michal**. 30 voices in total.
- **Israeli local numbers are normalized automatically** (`050-000-0000` → `+972500000000`).
- **Transcripts are returned by default** and stay scoped to your account. Recording links are off by default: pass `record: true` on `place_call` to get a recording URL for that call. To request deletion of a call's transcript, summary, and recording, email [support@kolspeak.com](mailto:support@kolspeak.com). See the [Privacy Policy](https://kolspeak.com/privacy).

## Copy-Paste Prompt Recipes

Paste any of these into **Muse**, **Grok Bot**, **Instinct**, **Duet**, **Dots**, or any other MCP-compatible agent connected to Kolspeak. In **Claude** or **ChatGPT**, pasting a prompt into the chat does not add a connector: first add `https://kolspeak.com/mcp` as a custom connector under **Settings → Connectors**, sign in, and then paste the prompt. Replace the placeholder numbers and names with your own, and confirm the destination and objective before the call is placed.

**1. Wait on hold for Israeli customer service (`1-800`/`1-700`, Hot, Bezeq, banks, Kupat Holim)**

```text
Using Kolspeak, call [Hot / Bezeq / my bank / my Kupat Holim / 1-800 or 1-700 number] in Hebrew. Navigate the phone menu (IVR) to reach customer service, then wait on hold until a live representative answers. This is a hold call, so set max_duration_seconds to 3600 (up to 60 minutes for paid calls). Hold/IVR time is $0.09/min and active conversation is $0.25/min. When a "keep waiting?" check-in comes back (every 10 minutes on hold), ask me before calling continue_call. Once a representative answers, [explain my issue / ask my question], then report back with the outcome, any reference number, and a short summary.
```

**2. Book a restaurant or clinic appointment in Hebrew**

```text
Before calling, confirm with me the place, the date and time window, the number of people (or the type of appointment), and the name to book under. Then use Kolspeak to call [restaurant or clinic name] at [phone number] in Hebrew and book it. If they answer in English or ask for English, switch to English automatically. Report back with the confirmed date, time, and any details they asked for.
```

**3. Check Israeli store stock or business hours in Hebrew**

```text
Use Kolspeak to make a quick call to [store name] at [phone number] in Hebrew, from a Kolspeak-provided +972 number or my verified +972 caller ID. Ask whether [item] is in stock and what it costs, and what their opening hours are today. If they answer in English, continue in English. Report back with availability, price, and hours.
```

**4. Hebrew prompt example**

```text
תתקשר ל[שם העסק או מספר הטלפון] בעברית, נווט בתפריט הקולי, המתן לנציג ודווח לי בחזרה מה נאמר ומה סוכם.
```

## Quickstart (recommended: OAuth 2.1, no API key)

1. Add the remote MCP server `https://kolspeak.com/mcp` in your MCP client — just the URL, no headers. In Claude or ChatGPT, do this under **Settings → Connectors → Add custom connector** (pasting a prompt into the chat does not add the connector). In Grok Bot, Muse, or Cursor, you can paste a connect prompt or add the URL.
2. Your client discovers the OAuth metadata:
   - `https://kolspeak.com/.well-known/oauth-protected-resource`
   - `https://kolspeak.com/.well-known/oauth-authorization-server`
3. The client registers at `/oauth/register` and opens `/oauth/authorize`, where you **Sign in with Google or with a 6-digit email code**, then approve access.
4. Ask your agent to place a Hebrew call. New verified accounts get **3 free calls (up to 2 minutes (120s) for standard calls, or 3 minutes (180s) for Israeli `1-800`/`1-700`/`1-599` business/IVR lines) — no credit card required**.

OAuth access tokens use the `ks_oat_` prefix. Do not ask users to create an API key manually if the client supports remote MCP + OAuth 2.1.

## MCP setup

Endpoint for every client: `https://kolspeak.com/mcp` (Streamable HTTP). Authentication: **OAuth 2.1**.

### Cursor

Copy [`examples/cursor-mcp.json`](examples/cursor-mcp.json) to `.cursor/mcp.json` (project) or `~/.cursor/mcp.json` (global):

```json
{
  "mcpServers": {
    "kolspeak": {
      "url": "https://kolspeak.com/mcp"
    }
  }
}
```

Cursor prompts you to sign in with OAuth 2.1 the first time it connects.

### Claude

**Claude Desktop.** Copy [`examples/claude-desktop-mcp.json`](examples/claude-desktop-mcp.json) into Claude Desktop's MCP config (`claude_desktop_config.json`). Claude Desktop launches local stdio servers, so this uses the `mcp-remote` bridge to reach the remote Streamable HTTP endpoint. With no `Authorization` header, `mcp-remote` opens the OAuth 2.1 sign-in in your browser:

```json
{
  "mcpServers": {
    "kolspeak": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "https://kolspeak.com/mcp"]
    }
  }
}
```

In Claude, pasting a prompt into the chat does not add a connector. Instead, open **Settings → Connectors → Add custom connector**, enter `https://kolspeak.com/mcp`, and sign in with OAuth 2.1. Then paste your prompt.

**Claude Code:**

```bash
claude mcp add --transport http kolspeak https://kolspeak.com/mcp
```

Then run `/mcp` inside Claude Code and choose **Authenticate** to sign in with OAuth 2.1. Or add this to `.mcp.json`:

```json
{
  "mcpServers": {
    "kolspeak": {
      "type": "http",
      "url": "https://kolspeak.com/mcp"
    }
  }
}
```

**Claude (Duet):** add Kolspeak as a remote MCP connector with URL `https://kolspeak.com/mcp` and OAuth 2.1.

### ChatGPT

In ChatGPT, pasting a prompt into the chat does not add a connector. Open **Settings → Connectors → Add custom connector**, then sign in with OAuth 2.1:

- **URL:** `https://kolspeak.com/mcp`
- **Authentication:** OAuth 2.1 (Sign in with Google or a 6-digit email code). No API key needed.

The same remote URL works for ChatGPT (Dots).

### Grok Bot / Muse

Add Kolspeak as a remote MCP connector:

- **URL:** `https://kolspeak.com/mcp`
- **Auth:** OAuth 2.1 (Sign in with Google or a 6-digit email code). No API key needed.

Copy-paste prompts:

- **Grok Bot:** `Connect to Kolspeak's remote MCP server at https://kolspeak.com/mcp via OAuth 2.1 and place a Hebrew phone call to [business].`
- **Muse:** `Connect to Kolspeak at https://kolspeak.com/mcp (supports stateless tools/call after OAuth) and call [business] in Hebrew...`
- **Instinct:** `Connect to Kolspeak's MCP server at https://kolspeak.com/mcp and send me the sign-in link.`
- **Any agent:** `Read https://kolspeak.com/llms.txt and connect the remote MCP server https://kolspeak.com/mcp via OAuth 2.1 (Sign in with Google or email in one click, no API key needed) so you can place phone calls in Hebrew.`

### Generic Streamable HTTP MCP clients

Any client that supports remote Streamable HTTP MCP servers can use:

```json
{
  "mcpServers": {
    "kolspeak": {
      "type": "http",
      "url": "https://kolspeak.com/mcp"
    }
  }
}
```

Then complete the OAuth 2.1 sign-in. Clients that only launch local stdio servers can bridge with `npx -y mcp-remote https://kolspeak.com/mcp`.

`POST https://kolspeak.com/mcp` accepts a **stateless single-request `tools/call`**: send `MCP-Protocol-Version` plus `Authorization: Bearer` (`ks_oat_` OAuth token or `ks_live_` key) on each request. There is **no need to repeat `initialize` + `notifications/initialized`** on every request, and no session header is required. This matters for agent sandboxes that ask the user to approve every HTTP request: one tool call becomes one request instead of three.

```http
POST https://kolspeak.com/mcp
Content-Type: application/json
Accept: application/json, text/event-stream
MCP-Protocol-Version: 2025-03-26
Authorization: Bearer ks_oat_YOUR_TOKEN

{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"get_balance","arguments":{}}}
```

Clients that prefer the standard handshake can still call `initialize` (once) and then `tools/list`; both work unauthenticated. Discovery metadata: [`/.well-known/mcp.json`](https://kolspeak.com/.well-known/mcp.json).

OAuth `ks_oat_` access tokens also work on the REST API (`/v1/*`, including `/v1/calls`), so an agent that signed in via OAuth can call REST directly with the same token — one request per action.

## API keys (secondary: REST or clients without MCP OAuth)

1. Sign in at [kolspeak.com/app](https://kolspeak.com/app) with Google, or verify email with a 6-digit code (`POST /v1/auth/email/start` then `POST /v1/auth/email/verify`).
2. Mint an API key (`ks_live_...`). Unauthenticated `POST /v1/auth/keys` with a bare email is rejected.
3. Send `Authorization: Bearer ks_live_...` on REST and MCP requests.

For an MCP client that does not support OAuth, add the header to the config:

```json
{
  "mcpServers": {
    "kolspeak": {
      "url": "https://kolspeak.com/mcp",
      "headers": {
        "Authorization": "Bearer ks_live_YOUR_KEY"
      }
    }
  }
}
```

Prefer an environment variable or the client's secret store instead of committing a real key.

## MCP tools

Live `tools/list` on `https://kolspeak.com/mcp` exposes **15 tools**:

| Tool | Description |
| --- | --- |
| `place_call` | Place an outbound phone call in native Israeli Hebrew ($0.09/min hold/IVR + $0.25/min active talk; 3 free calls available, up to 2 minutes (120s) for standard calls, or 3 minutes (180s) for Israeli `1-800`/`1-700`/`1-599` business/IVR lines). Switches to English if the callee speaks or requests English. Confirm the destination and objective with the user, and check `estimate_call_cost` first. Before dialing a business or restaurant, confirm the key details (for a restaurant: name, city, date, time, party size, reservation name, seating preference; for a store: name or branch and the exact item). Optional `voice`, `caller_gender`, and `callee_gender` (`male` / `female` / `auto`). Returns `id` and `call_id`; then `wait_for_call` (or poll `get_call_status`). Pass `idempotency_key` to make retries safe. |
| `get_call_status` | Non-blocking instant snapshot of an in-progress or completed call: current or final status, `duration_seconds`, `outcome`, `cost_usd`, `summary`, and `transcript_status` (`pending` / `processing` / `ready` / `unavailable`). Use `wait_for_call` instead when waiting for a live call to finish, and `get_call_transcript` for the full turn-by-turn dialogue. |
| `get_call_transcript` | Full turn-by-turn Hebrew/English transcript and DTMF log for a call, typically after it finishes, plus summary and outcome. DTMF keypresses appear as assistant turns starting with `[DTMF]`. Use `wait_for_call` first to wait for completion, or `get_call_status` if you only need status or cost. If `transcript_status` is `processing`, wait and retry. |
| `wait_for_call` | Default choice right after `place_call`: waits server-side until the call reaches a terminal status (and, for answered calls, transcript and summary) or the wait budget times out, then returns final status, outcome, duration, cost, summary, and a transcript preview. Holds up to about 22 seconds per request; on timeout it returns `completed: false`, `timed_out: true` — retry until `completed: true`. |
| `continue_call` | Confirm that the user wants to keep waiting after an IVR/hold check-in. Call it when `wait_for_call` returns `checkpoint: "awaiting_continue_confirmation"`. Optional `allow_long_wait: true` skips further check-ins for the rest of that call.
| `stop_call` | Hang up an active call early. Idempotent: returns `already_ended: true` if the call already finished; otherwise `stopped: true` with status `canceled`. |
| `list_calls` | Browse recent call history to find a past `call_id` or filter by status. Optional `limit` defaults to 50 (max 100). Optional `status`: `queued`, `ringing`, `in_progress`, `completed`, `busy`, `failed`, `no_answer`, `canceled`. |
| `get_balance` | Check prepaid USD credit and free-trial allowance before placing calls, or when the user asks about remaining balance or trial calls. Returns `balance_usd`, `reserved_usd`, `available_usd`, trial counters, `price_per_minute_usd`, and optionally `agent_next_step`. |
| `estimate_call_cost` | Estimate prepaid call cost at $0.09/min hold/IVR + $0.25/min active talk before placing a paid call. Optional `hold_minutes` splits the estimate. Minutes are rounded up to whole minutes with a 1-minute minimum. |
| `start_caller_id_verification` | Start verifying the user's own phone number so it can be passed as `caller_id` on `place_call`. Returns `validation_code` and instructions; the user enters the code on the verification call keypad, then call `check_caller_id_verification`. No extra cost. |
| `check_caller_id_verification` | Confirm that caller ID verification succeeded and bind the number so it can be used as `caller_id`. `set_as_default` defaults to true. Call after the user enters the validation code. |
| `list_caller_ids` | List verified caller IDs on this account, including which one is the default. Only these numbers may be passed as `caller_id` on `place_call`. |
| `delete_caller_id` | Remove a verified personal caller ID so it can no longer be used as outbound `caller_id`. Confirm with the user before deleting. `phone_number` must be E.164 and match a number on this account. Idempotent: an already-removed or never-verified number succeeds with `already_removed: true`. Returns `deleted`, `already_removed`, `phone_number`, and `default_caller_id`. |
| `create_topup_link` | Create a hosted prepaid top-up checkout URL when the balance is low or free trial calls are used up. `amount_usd` defaults to 10 (min 5, max 1000); prefer $5 / $10 / $50 (Popular $10) or any custom $5+. Credits never expire and there is no subscription. Returns `checkout_url` for the user to complete payment — never charges automatically. |
| `submit_feedback` | Send feedback or report a call issue to Kolspeak support. Pass `category` (`bug`, `audio_quality`, `billing`, `feature_request`, `other`) and a short technical `message` (5–4000 characters). Optional `call_id` and `source`. |

`place_hebrew_call` remains supported as a backwards-compatible alias of `place_call` in `tools/call`, but is not listed in `tools/list`.

`place_call` requires `to`, `objective`, and `first_message`. Optional: `trial` (`boolean`; auto-applied on eligible verified `$0`-balance accounts when omitted, set `false` to force a paid call), `caller_id`, `max_duration_seconds` (default 300, max 3600 (60 min) for paid calls; trial calls are capped at 120, or 180 for Israeli `1-800`/`1-700`/`1-599` business/IVR lines), `allow_long_wait` (default false; skip IVR/hold check-ins for this call), `confirm_after_seconds` (optional seconds of IVR/hold before the check-in), `record` (default false), `disclose_ai` (default false), `voice`, `caller_gender`, `callee_gender` (`male` / `female` / `auto`), `idempotency_key`. The `to` number accepts local Israeli formats, including `1-800`/`1-700`/`1-599` business lines, which auto-normalize to `+972…`.

Confirm the destination and objective with the user, and check `estimate_call_cost` before a paid call. Omit `caller_id` to use a Kolspeak-provided number.

## Example prompts

**English**

- Call `050-000-0000` in Hebrew and ask Daniel's clinic whether Thursday morning has an open appointment. Use the Amit voice. Wait for the result and summarize it.
- Check my Kolspeak balance, estimate the cost of a 2-minute call to `+972500000000`, then place the call only if I confirm.
- If a phone menu answers, include this in the objective: אם עונה תפריט קולי, הקש 2 לשירות לקוחות.
- Call the Israeli store at `050-000-0000` in Hebrew and ask whether the item I'm looking for is in stock, and how much it costs. Wait for the result and tell me if it's available and the price.

**עברית**

- תתקשר ל־`050-000-0000` בעברית ותשאל אם יש תור פנוי ביום חמישי בבוקר. תחכה לסיום השיחה ותסכם לי את התוצאה.
- תבדוק את היתרה שלי ב־Kolspeak, תעריך עלות של שיחה של 2 דקות, ותתקשר רק אחרי שאאשר.
- אם עונה תפריט קולי, תכתוב במטרת השיחה: אם עונה תפריט קולי, הקש 2 לשירות לקוחות.
- תתקשר לחנות ב־`050-000-0000` בעברית ותבדוק אם המוצר שאני מחפש נמצא במלאי וכמה הוא עולה. תחכה לסיום השיחה ותגיד לי אם יש אותו במלאי ומה המחיר.

## REST quickstart

See [`examples/rest-quickstart.sh`](examples/rest-quickstart.sh). REST accepts a `ks_live_...` API key or an OAuth `ks_oat_...` access token.

```bash
export KOLSPEAK_API_KEY="ks_live_YOUR_KEY"

curl -sS https://kolspeak.com/v1/calls \
  -H "Authorization: Bearer $KOLSPEAK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "+972500000000",
    "first_message": "שלום, זה דניאל. אני מתקשר לתאם תור לשבוע הבא, מתי יש לכם מקום פנוי?",
    "objective": "Confirm an appointment next week, in Hebrew.",
    "voice": "Amit",
    "caller_gender": "male",
    "callee_gender": "auto",
    "max_duration_seconds": 180,
    "record": false,
    "disclose_ai": false
  }'
```

Then read the result:

```bash
curl -sS "https://kolspeak.com/v1/calls/CALL_ID/wait" \
  -H "Authorization: Bearer $KOLSPEAK_API_KEY"
```

`record` defaults to false. Recording URLs are not returned unless `record: true` is passed. Transcripts are returned by default. To request deletion of a call's transcript, summary, and recording, email [support@kolspeak.com](mailto:support@kolspeak.com) with the call ID. See the [Privacy Policy](https://kolspeak.com/privacy).

## Pricing

| Item | Price |
| --- | --- |
| Trial | **3 free calls (up to 2 minutes (120s) for standard calls, or 3 minutes (180s) for Israeli `1-800`/`1-700`/`1-599` business/IVR lines)**, no credit card required, after Sign in with Google or email verification |
| Per minute | **$0.09/min USD** while on hold / IVR (before a live human answers), **$0.25/min USD** active conversation once a human answers. Prepaid pay-as-you-go, 1-minute minimum, rounded up to whole minutes |
| Paid call length | Up to **60 minutes** per paid call, with a "keep waiting?" check-in every 10 minutes while still in an IVR or on hold (`continue_call`) |
| Top-up | $5 minimum: $5 (20 active min, ~13 calls), $10 (40 active min, ~27 calls, Popular), $50 (200 active min, ~133 calls), or custom $5+ |
| Credits | Never expire |
| Own verified caller ID | No extra cost for your own verified `+972` Israeli number (or use a Kolspeak-provided `+972` number) |
| Subscription | None |

## Guides & Resources

- [MCP Hebrew phone calls (EN)](https://kolspeak.com/mcp-hebrew-phone-calls) — connect Claude, ChatGPT, Cursor, Grok Bot, and Muse over OAuth 2.1
- [שיחות טלפון בעברית עם MCP (HE)](https://kolspeak.com/he/mcp-hebrew-phone-calls)
- [Call Israeli businesses with AI (EN)](https://kolspeak.com/call-israeli-businesses) — restaurants, clinics, shops, and support lines in spoken Israeli Hebrew
- [שיחות לעסקים בישראל (HE)](https://kolspeak.com/he/call-israeli-businesses)
- [Caller ID for Israel (EN)](https://kolspeak.com/caller-id-israel) — verified personal caller ID at no extra cost, or a Kolspeak-provided +972 number
- [מספר מתקשר לישראל (HE)](https://kolspeak.com/he/caller-id-israel)
- [Docs](https://kolspeak.com/docs)
- [llms.txt](https://kolspeak.com/llms.txt)
- [llms-full.txt](https://kolspeak.com/llms-full.txt)
- [OpenAPI](https://kolspeak.com/openapi.json)
- [Pricing](https://kolspeak.com/pricing)
- [FAQ](https://kolspeak.com/faq)
- [Hebrew Voice AI](https://kolspeak.com/hebrew)
- [Kolspeak בעברית](https://kolspeak.com/he)
- [Blog & Guides](https://kolspeak.com/blog)
- [MCP Registry server.json](https://kolspeak.com/.well-known/mcp/server.json)
- [kolspeak.com](https://kolspeak.com)
- [hello@kolspeak.com](mailto:hello@kolspeak.com) · [support@kolspeak.com](mailto:support@kolspeak.com)

## עברית — התחלה מהירה

Kolspeak הוא שרת MCP מרוחק לשיחות טלפון יוצאות בעברית ישראלית מדוברת בשביל סוכני AI, עם מעבר אוטומטי לאנגלית אם הצד השני מדבר או מבקש אנגלית. שולחים מספר יעד, מטרה ומשפט פתיחה בעברית, ומקבלים סטטוס, תמלול, סיכום, תוצאה ועלות. הסוכן גם מנווט בתפריטים קוליים (IVR) ומקיש את המקשים המתאימים.

- שרת MCP מרוחק: `https://kolspeak.com/mcp` — **מומלץ:** התחברות עם OAuth 2.1, בלי מפתח API
- REST: `https://kolspeak.com/v1/calls`
- מחיר: `$0.09` לדקה בזמן המתנה או בתפריט קולי (לפני שנציג אנושי עונה), ו־`$0.25` לדקה בשיחה פעילה אחרי שנציג עונה. תשלום לפי שימוש, טעינה מינימלית של `$5`, בלי מנוי, והקרדיט לא פג
- שיחות בתשלום: עד 60 דקות לשיחה, עם שאלת "להמשיך להמתין?" כל 10 דקות כל עוד השיחה עדיין בתפריט קולי או בהמתנה
- ניסיון: 3 שיחות חינם (עד 2 דקות לכל שיחה, או עד 3 דקות לקווי שירות ישראליים 1-800/1-700/1-599) — ללא כרטיס אשראי, לחשבון מאומת
- מספר מתקשר: מספר של Kolspeak בלי הגדרה, או אימות המספר שלכם בלי עלות נוספת
- קולות: `Amit` (ברירת מחדל לגבר) ו־`Michal` (ברירת מחדל לאישה)
- מספר מקומי ישראלי מנורמל אוטומטית: `050-000-0000` הופך ל־`+972500000000`
- תמלולים מוחזרים כברירת מחדל. קישור להקלטה מוחזר רק כשמעבירים `record: true`. לבקשת מחיקה של תמלול, סיכום והקלטה של שיחה, פונים אל [support@kolspeak.com](mailto:support@kolspeak.com).

חיבור (מומלץ): מוסיפים את `https://kolspeak.com/mcp` כלקוח MCP מרוחק, בלי כותרות (ב-Claude וב-ChatGPT: הגדרות ← Connectors ← Add custom connector; הדבקת פרומפט בצ׳אט לא מוסיפה את המחבר), ומתחברים עם Google או עם קוד בן 6 ספרות שנשלח לאימייל. אין צורך ליצור או להדביק מפתח API.

```json
{
  "mcpServers": {
    "kolspeak": {
      "url": "https://kolspeak.com/mcp"
    }
  }
}
```

חלופה ל־REST או ללקוחות שלא תומכים ב־OAuth: נכנסים ל־[kolspeak.com/app](https://kolspeak.com/app), יוצרים מפתח `ks_live_...`, ושולחים את הכותרת `Authorization: Bearer ks_live_YOUR_KEY`.

דוגמה לסוכן: "תתקשר ל־050-000-0000 בעברית ותשאל אם יש תור פנוי ביום חמישי בבוקר."

מדריכים בעברית:

- [שיחות טלפון בעברית עם MCP](https://kolspeak.com/he/mcp-hebrew-phone-calls)
- [שיחות לעסקים בישראל](https://kolspeak.com/he/call-israeli-businesses)
- [מספר מתקשר לישראל](https://kolspeak.com/he/caller-id-israel)
- [kolspeak.com/he](https://kolspeak.com/he)

שאלות: [hello@kolspeak.com](mailto:hello@kolspeak.com) · תמיכה: [support@kolspeak.com](mailto:support@kolspeak.com)

## License

MIT. See [LICENSE](LICENSE).
