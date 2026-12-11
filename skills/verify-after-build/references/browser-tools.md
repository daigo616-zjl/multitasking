# Playwright MCP browser tools

Load these tools with ToolSearch before the first browser step when they are not registered. Follow the tool's own instructions.

| Tool | Use |
| --- | --- |
| `browser_navigate` | Open the user-facing route or deep link under test. |
| `browser_snapshot` | Read the accessibility tree; take role and accessible names from it as locators. |
| `browser_click`, `browser_type`, `browser_fill_form` | Perform the real click, typing or form fill a user would do. |
| `browser_press_key` | Exercise keyboard paths, shortcuts, and focus order. |
| `browser_wait_for` | Wait for the expected state to appear instead of sleeping. |
| `browser_console_messages`, `browser_network_requests` | Collect failure evidence for the report. |
| `browser_take_screenshot` | Save the visual artifact into the run directory. |

Rules:

- Locate by role and accessible name, or by project test IDs. Never by CSS position, selector depth or coordinates.
- Save every artifact into the run directory named by the report, not a temp path.
- Close only the pages this run opened, or the browser instance this run started.
