# Kolspeak — Hebrew Phone Calls for AI Agents (MCP Server & REST API)

[![Official MCP Registry](https://img.shields.io/badge/Official%20MCP%20Registry-io.github.kolspeak%2Fkolspeak-blue)](https://registry.modelcontextprotocol.io/?q=io.github.kolspeak%2Fkolspeak)
[![Glama](https://glama.ai/mcp/connectors/io.github.kolspeak/kolspeak/badges/score.svg)](https://glama.ai/mcp/connectors/io.github.kolspeak/kolspeak)
[![Listed on mcpservers.org](https://mcpservers.org/badge.svg)](https://mcpservers.org/servers/kolspeak/kolspeak-mcp)

Kolspeak places outbound phone calls in natural spoken Israeli Hebrew for AI agents. Send a destination, an objective, and a Hebrew opening line. Get back status, transcript, summary, and outcome.

Kolspeak works with **Muse**, **Grok Bot**, **Instinct**, **Claude (Duet)**, **ChatGPT (Dots)**, **Cursor**, and any MCP-compatible client or REST app.

- **Website:** [kolspeak.com](https://kolspeak.com)
- **Remote MCP:** `https://kolspeak.com/mcp` (Streamable HTTP, OAuth 2.1 — no API key required)
- **REST API:** `https://kolspeak.com/v1`
- **Contact:** [hello@kolspeak.com](mailto:hello@kolspeak.com) · [support@kolspeak.com](mailto:support@kolspeak.com)

## Why Kolspeak

- **Natural spoken Israeli Hebrew**, with seamless switching to English if the callee speaks or requests English.
- **Remote MCP server** at `https://kolspeak.com/mcp`. **Recommended:** connect with **OAuth 2.1** — no API key needed. `Authorization: Bearer ks_live_...` API keys remain available for REST or clients without MCP OAuth.
- **Prepaid `$0.22/min` USD**, 1-minute minimum, rounded up to whole minutes. **No subscription.**
- **3 free calls (up to 90s each) — no credit card required** (for verified accounts; Sign in with Google or email verification).
- **Caller ID:** use a Kolspeak-provided number with no setup, or verify your own number and use it as `caller_id` at **no extra cost**.
- **Hebrew voices:** default male voice **Amit**, default female voice **Michal**. 30 voices in total.
- **Israeli local numbers are normalized automatically** (`050-000-0000` → `+972500000000`).
- **Transcripts are saved by default** and stay scoped to your account.
- **Diagnostic audio** is retained internally for up to **14 days**, then deleted automatically. Delete a call's transcript and diagnostic audio immediately with `DELETE /v1/calls/{call_id}` (MCP: `delete_call_content`).

## Quickstart (recommended: OAuth 2.1, no API key)

1. Add the remote MCP server `https://kolspeak.com/mcp` in your MCP client — just the URL, no headers.
2. Your client discovers the OAuth metadata:
   - `https://kolspeak.com/.well-known/oauth-protected-resource`
   - `https://kolspeak.com/.well-known/oauth-authorization-server`
3. The client registers at `/oauth/register` and opens `/oauth/authorize`, where you **Sign in with Google or with a 6-digit email code**, then approve access.
4. Ask your agent to place a Hebrew call. New verified accounts get **3 free calls (up to 90s each) — no credit card required**.

OAuth access tokens use the `ks_oat_` prefix. Do not ask users to create an API key manually if the client supports remote MCP + OAuth 2.1.

## MCP setup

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

### Claude Desktop

Copy [`examples/claude-desktop-mcp.json`](examples/claude-desktop-mcp.json) into Claude Desktop's MCP config (`claude_desktop_config.json`). Claude Desktop launches local stdio servers, so this uses the `mcp-remote` bridge to reach the remote Streamable HTTP endpoint. With no `Authorization` header, `mcp-remote` opens the OAuth 2.1 sign-in in your browser:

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

If your Claude Desktop build supports remote custom connectors, you can instead add `https://kolspeak.com/mcp` as a connector and sign in with OAuth 2.1.

### Claude Code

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

### Muse, Grok Bot, Instinct, ChatGPT (Dots), and Claude (Duet)

Add Kolspeak as a remote MCP connector:

- **URL:** `https://kolspeak.com/mcp`
- **Auth:** OAuth 2.1 (Sign in with Google or a 6-digit email code). No API key needed.

In your agent's MCP or connector settings, add a remote (custom) MCP server with the URL above, then sign in with OAuth 2.1. The same remote URL works in ChatGPT and Grok.

Copy-paste prompts:

- **Instinct:** `Connect to Kolspeak's MCP server at https://kolspeak.com/mcp and send me the sign-in link.`
- **Muse:** `Connect to Kolspeak at https://kolspeak.com/mcp (supports stateless tools/call after OAuth) and call [business] in Hebrew...`
- **Any agent:** `Read https://kolspeak.com/llms.txt and connect the remote MCP server https://kolspeak.com/mcp via OAuth 2.1 (Sign in with Google or email in one click, no API key needed) so you can place phone calls in Hebrew.`

### Streamable HTTP and stateless `tools/call`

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

Live `tools/list` on `https://kolspeak.com/mcp` (server `kolspeak` 1.0.0) exposes **14 tools**:

| Tool | Description |
| --- | --- |
| `place_call` | Place an outbound phone call in native Israeli Hebrew ($0.22/min USD; 3 free calls, up to 90s each, available). Switches to English if the callee speaks or requests English. |
| `get_call_status` | Get status, duration, cost, summary, outcome, and transcript status for a call. |
| `get_call_transcript` | Get the Hebrew transcript turns for a call. DTMF keypresses appear as assistant turns whose text begins with `[DTMF]`. |
| `wait_for_call` | Wait until a call reaches a terminal status, then return status, transcript, summary, duration, and cost in one response (holds up to ~22 seconds per request; retry if it times out). |
| `stop_call` | Hang up / terminate an active call mid-flight. Idempotent if the call already ended. |
| `list_calls` | List recent calls on this account. Optional `limit` and `status` filter. |
| `get_balance` | Get prepaid USD balance, reserved credit, and free-trial status. |
| `delete_call_content` | Delete a finished call's transcript, summary, and diagnostic audio immediately. Billing metadata stays on the account. |
| `estimate_call_cost` | Estimate prepaid cost at $0.22 per minute, rounded up to whole minutes. Check this before placing a paid call. |
| `start_caller_id_verification` | Start verifying the user's own phone number so outbound calls can present it as `caller_id`. Returns a 6-digit `validation_code`. |
| `check_caller_id_verification` | Confirm that the user completed phone verification and bind the number to this account. |
| `list_caller_ids` | List verified caller IDs bound to this account and which one is default. |
| `create_topup_link` | Create a prepaid credit checkout link for this account. `amount_usd` defaults to 5 (minimum 5). |
| `submit_feedback` | Send feedback or report a call issue to Kolspeak support when troubleshooting or requested. |

`place_hebrew_call` remains supported as a backwards-compatible alias of `place_call` in `tools/call`, but is no longer listed in `tools/list`.

`place_call` requires `to`, `objective`, and `first_message`. Optional: `trial` (`boolean`; auto-applied on eligible verified `$0`-balance accounts when omitted, set `false` to force a paid call), `caller_id`, `max_duration_seconds` (default 300, max 600; trial calls are capped at 90), `record` (default false), `disclose_ai` (default false), `voice`, `caller_gender`, `callee_gender` (`male` | `female` | `auto`), `idempotency_key`.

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

Delete the transcript and diagnostic audio:

```bash
curl -sS -X DELETE "https://kolspeak.com/v1/calls/CALL_ID" \
  -H "Authorization: Bearer $KOLSPEAK_API_KEY"
```

`record` defaults to false. Recording URLs are not returned unless `record: true` is passed.

## Pricing

| Item | Price |
| --- | --- |
| Per minute | $0.22 USD, 1-minute minimum, rounded up to whole minutes |
| Trial | 3 free calls (up to 90s each) after Sign in with Google or email verification — no credit card required |
| Top-up | $5 (22 min, ~15 calls), $15 (68 min, ~45 calls, Popular), $50 (227 min, ~150 calls), or custom $5+ |
| Own verified caller ID | No extra cost |
| Subscription | None |

## Links

- [kolspeak.com](https://kolspeak.com)
- [Kolspeak בעברית](https://kolspeak.com/he)
- [Docs](https://kolspeak.com/docs)
- [Hebrew Voice AI](https://kolspeak.com/hebrew)
- [Blog & Guides](https://kolspeak.com/blog)
- [FAQ](https://kolspeak.com/faq)
- [Pricing](https://kolspeak.com/pricing)
- [llms.txt](https://kolspeak.com/llms.txt)
- [OpenAPI](https://kolspeak.com/openapi.json)
- [MCP Registry server.json](https://kolspeak.com/.well-known/mcp/server.json)
- [hello@kolspeak.com](mailto:hello@kolspeak.com)

## עברית — התחלה מהירה

Kolspeak מבצעת שיחות טלפון יוצאות בעברית ישראלית מדוברת בשביל סוכני AI. שולחים מספר יעד, מטרה ומשפט פתיחה בעברית, ומקבלים סטטוס, תמלול, סיכום, תוצאה ועלות.

- שרת MCP מרוחק: `https://kolspeak.com/mcp` — **מומלץ:** התחברות עם OAuth 2.1, בלי מפתח API
- REST: `https://kolspeak.com/v1/calls`
- מחיר: `$0.22` לדקה, תשלום מראש, בלי מנוי
- ניסיון: 3 שיחות חינם (עד 90 שניות לכל שיחה) — ללא כרטיס אשראי, לחשבון מאומת
- מספר מתקשר: מספר של Kolspeak בלי הגדרה, או אימות המספר שלכם בלי עלות נוספת
- קולות: `Amit` (ברירת מחדל לגבר) ו־`Michal` (ברירת מחדל לאישה)
- מספר מקומי ישראלי מנורמל אוטומטית: `050-000-0000` הופך ל־`+972500000000`
- תמלולים נשמרים כברירת מחדל. אודיו אבחוני נשמר עד 14 יום. מחיקה מיידית: `DELETE /v1/calls/{call_id}`

חיבור (מומלץ): מוסיפים את `https://kolspeak.com/mcp` כלקוח MCP מרוחק, בלי כותרות, ומתחברים עם Google או עם קוד בן 6 ספרות שנשלח לאימייל. אין צורך ליצור או להדביק מפתח API.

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

דף בעברית: [kolspeak.com/he](https://kolspeak.com/he)

שאלות: [hello@kolspeak.com](mailto:hello@kolspeak.com) · תמיכה: [support@kolspeak.com](mailto:support@kolspeak.com)

## License

MIT. See [LICENSE](LICENSE).
