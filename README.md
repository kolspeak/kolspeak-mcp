# Kolspeak — Hebrew Phone Calls for AI Agents (MCP Server & REST API)

Kolspeak places outbound phone calls in natural spoken Israeli Hebrew for AI agents. Send a destination, an objective, and a Hebrew opening line. Get back status, transcript, summary, and outcome.

Kolspeak works with **Muse**, **Grok Bot**, **Instinct**, **Claude (Duet)**, **ChatGPT (Dots)**, **Cursor**, and any MCP-compatible client or REST app.

- **Website:** [kolspeak.com](https://kolspeak.com)
- **Remote MCP:** `https://kolspeak.com/mcp` (Streamable HTTP)
- **REST API:** `https://kolspeak.com/v1`
- **Contact:** [hello@kolspeak.com](mailto:hello@kolspeak.com) · [support@kolspeak.com](mailto:support@kolspeak.com)

## Why Kolspeak

- **Natural spoken Israeli Hebrew**, with seamless switching to English if the callee speaks or requests English.
- **Remote MCP server** at `https://kolspeak.com/mcp`, with **OAuth 2.1** and **API key** auth (`Authorization: Bearer ks_live_...`).
- **Prepaid `$0.22/min` USD**, 1-minute minimum, rounded up to whole minutes. **No subscription.**
- **1 free 60-second trial call — no credit card required** (for verified accounts; Sign in with Google or email verification).
- **Caller ID:** use a Kolspeak-provided number with no setup, or verify your own number and use it as `caller_id` at **no extra cost**.
- **Hebrew voices:** default male voice **Amit**, default female voice **Michal**. 30 voices in total.
- **Israeli local numbers are normalized automatically** (`050-000-0000` → `+972500000000`).
- **Transcripts are saved by default** and stay scoped to your account.
- **Diagnostic audio** is retained internally for up to **14 days**, then deleted automatically. Delete a call's transcript and diagnostic audio immediately with `DELETE /v1/calls/{call_id}` (MCP: `delete_call_content`).

## Get a key

1. Sign in at [kolspeak.com/app](https://kolspeak.com/app) with Google, or verify email with a 6-digit code (`POST /v1/auth/email/start` then `POST /v1/auth/email/verify`).
2. Mint an API key (`ks_live_...`). Unauthenticated `POST /v1/auth/keys` with a bare email is rejected.
3. Send `Authorization: Bearer ks_live_...` on REST and MCP requests.

MCP clients that support OAuth 2.1 can discover:

- `https://kolspeak.com/.well-known/oauth-protected-resource`
- `https://kolspeak.com/.well-known/oauth-authorization-server`

Then register at `/oauth/register` and authorize at `/oauth/authorize` (Sign in with Google, email code, or an existing API key). OAuth access tokens use the `ks_oat_` prefix. Existing `ks_live_` keys keep working.

## MCP setup

Replace `ks_live_YOUR_KEY` with your key. Prefer an environment variable or the client's secret store instead of committing a real key.

### Cursor

Copy [`examples/cursor-mcp.json`](examples/cursor-mcp.json) to `.cursor/mcp.json` (project) or `~/.cursor/mcp.json` (global):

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

### Claude Desktop

Copy [`examples/claude-desktop-mcp.json`](examples/claude-desktop-mcp.json) into Claude Desktop's MCP config (`claude_desktop_config.json`). Claude Desktop launches local stdio servers, so this uses the `mcp-remote` bridge to reach the remote Streamable HTTP endpoint:

```json
{
  "mcpServers": {
    "kolspeak": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-remote",
        "https://kolspeak.com/mcp",
        "--header",
        "Authorization: Bearer ks_live_YOUR_KEY"
      ]
    }
  }
}
```

If your Claude Desktop build supports remote custom connectors, you can instead add `https://kolspeak.com/mcp` as a connector and authenticate with OAuth 2.1 or your API key.

### Claude Code

```bash
claude mcp add --transport http kolspeak https://kolspeak.com/mcp \
  --header "Authorization: Bearer ks_live_YOUR_KEY"
```

Or add this to `.mcp.json`:

```json
{
  "mcpServers": {
    "kolspeak": {
      "type": "http",
      "url": "https://kolspeak.com/mcp",
      "headers": {
        "Authorization": "Bearer ks_live_YOUR_KEY"
      }
    }
  }
}
```

### Muse, Grok Bot, Instinct, ChatGPT (Dots), and Claude (Duet)

Add Kolspeak as a remote MCP connector:

- **URL:** `https://kolspeak.com/mcp`
- **Auth:** OAuth 2.1, or header `Authorization: Bearer ks_live_YOUR_KEY`

In your agent's MCP or connector settings, add a remote (custom) MCP server with the URL above, then sign in with OAuth 2.1 or paste your API key. The same remote URL works in ChatGPT and Grok.

### Streamable HTTP clients

```http
POST https://kolspeak.com/mcp
Content-Type: application/json
Accept: application/json, text/event-stream
Authorization: Bearer ks_live_YOUR_KEY

{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"my-agent","version":"1.0"}}}
```

Then call `tools/list`. Discovery metadata: [`/.well-known/mcp.json`](https://kolspeak.com/.well-known/mcp.json).

## MCP tools

Live `tools/list` on `https://kolspeak.com/mcp` (server `kolspeak` 1.0.0):

| Tool | Description |
| --- | --- |
| `place_hebrew_call` | Place a real paid outbound phone call in native Israeli Hebrew ($0.22/min USD; free 60-second trial available). |
| `place_call` | Alias of `place_hebrew_call`. Same inputs: `to`, `objective`, `first_message`, plus optional caller ID, voice, and duration. |
| `get_call_status` | Get status, duration, cost, summary, and outcome for a call. |
| `get_call_transcript` | Get the Hebrew transcript turns for a call. DTMF keypresses appear as assistant turns whose text begins with `[DTMF]`. |
| `wait_for_call` | Wait until a call reaches a terminal status, then return status, transcript, summary, duration, and cost in one response. |
| `stop_call` | Hang up / terminate an active call mid-flight. Idempotent if the call already ended. |
| `list_calls` | List recent calls on this account. Optional `limit` and `status` filter. |
| `get_balance` | Get prepaid USD balance, reserved credit, and free-trial eligibility. |
| `delete_call_content` | Delete a finished call's transcript, summary, and diagnostic audio immediately. Billing metadata stays on the account. |
| `estimate_call_cost` | Estimate prepaid cost at $0.22 per minute, rounded up to whole minutes. Check this before placing a paid call. |
| `start_caller_id_verification` | Start verifying the user's own phone number so outbound calls can present it as `caller_id`. Returns a 6-digit `validation_code`. |
| `check_caller_id_verification` | Confirm that the user completed phone verification and bind the number to this account. |
| `list_caller_ids` | List verified caller IDs bound to this account and which one is default. |
| `create_topup_link` | Create a prepaid credit checkout link for this account. `amount_usd` defaults to 10 (minimum 10). |
| `submit_feedback` | Send feedback or report a problem to Kolspeak support. Agents should report unexpected call failures or quality issues with `source: "agent_auto"`. |

`place_hebrew_call` / `place_call` require `to`, `objective`, and `first_message`. Optional: `trial` (`boolean`; auto-applied on eligible verified `$0`-balance accounts when omitted, set `false` to force a paid call), `caller_id`, `max_duration_seconds` (default 300, max 600; trial calls are capped at 60), `record` (default false), `disclose_ai` (default false), `voice`, `caller_gender`, `callee_gender` (`male` | `female` | `auto`), `idempotency_key`.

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

See [`examples/rest-quickstart.sh`](examples/rest-quickstart.sh).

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
| Trial | 1 free 60-second call after Sign in with Google or email verification |
| Top-up | $10 (45 min), $25 (113 min), $50 (227 min), or custom $10+ |
| Own verified caller ID | No extra cost |
| Subscription | None |

## Links

- [kolspeak.com](https://kolspeak.com)
- [Docs](https://kolspeak.com/docs)
- [Hebrew Voice AI](https://kolspeak.com/hebrew)
- [Blog & Guides](https://kolspeak.com/blog)
- [FAQ](https://kolspeak.com/faq)
- [Pricing](https://kolspeak.com/pricing)
- [llms.txt](https://kolspeak.com/llms.txt)
- [OpenAPI](https://kolspeak.com/openapi.json)
- [hello@kolspeak.com](mailto:hello@kolspeak.com)

## עברית — התחלה מהירה

Kolspeak מבצעת שיחות טלפון יוצאות בעברית ישראלית מדוברת בשביל סוכני AI. שולחים מספר יעד, מטרה ומשפט פתיחה בעברית, ומקבלים סטטוס, תמלול, סיכום, תוצאה ועלות.

- שרת MCP מרוחק: `https://kolspeak.com/mcp` (OAuth 2.1 או מפתח API)
- REST: `https://kolspeak.com/v1/calls`
- מחיר: `$0.22` לדקה, תשלום מראש, בלי מנוי
- ניסיון: שיחת ניסיון חינמית אחת של עד 60 שניות לחשבון מאומת
- מספר מתקשר: מספר של Kolspeak בלי הגדרה, או אימות המספר שלכם בלי עלות נוספת
- קולות: `Amit` (ברירת מחדל לגבר) ו־`Michal` (ברירת מחדל לאישה)
- מספר מקומי ישראלי מנורמל אוטומטית: `050-000-0000` הופך ל־`+972500000000`
- תמלולים נשמרים כברירת מחדל. אודיו אבחוני נשמר עד 14 יום. מחיקה מיידית: `DELETE /v1/calls/{call_id}`

חיבור: נכנסים ל־[kolspeak.com/app](https://kolspeak.com/app), יוצרים מפתח `ks_live_...`, ומוסיפים את `https://kolspeak.com/mcp` עם הכותרת `Authorization: Bearer ks_live_YOUR_KEY`.

דוגמה לסוכן: "תתקשר ל־050-000-0000 בעברית ותשאל אם יש תור פנוי ביום חמישי בבוקר."

שאלות: [hello@kolspeak.com](mailto:hello@kolspeak.com) · תמיכה: [support@kolspeak.com](mailto:support@kolspeak.com)

## License

MIT. See [LICENSE](LICENSE).
