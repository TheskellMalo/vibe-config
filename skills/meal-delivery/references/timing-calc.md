# Timing calculation reference

Reference for `meal-delivery`. How to compute the order window from the target arrival time.

## Formula

```
order_deadline = target_arrival − restaurant_ETA − buffer
buffer         = 10–15 minutes (add 15–20 min at peak hours: 12:00–13:30, 18:30–20:30, weekends)
```

- `restaurant_ETA` comes from the platform page / web search for that restaurant at that time of day.
- If the platform supports **scheduled delivery**, pick the slot closest to `target_arrival − ETA` instead of ordering immediately.

## Worked examples

| Target arrival | ETA | Peak? | Buffer | Order by |
|---|---|---|---|---|
| 19:00 | 35 min | yes (18:30–20:30) | 20 min | 18:05 |
| 13:00 | 30 min | yes (lunch peak) | 15 min | 12:15 |
| 21:30 | 40 min | no | 15 min | 20:35 |
| 12:30 | 25 min | yes | 15 min | 11:50 |

## Rules

- Show the timeline briefly in chat ("Order by 18:05 to make 19:00 — we have until then").
- If the remaining window is under ~10 minutes, say so explicitly: "We're running out of time to place the order."
- Only present restaurants whose `target_arrival − ETA − buffer` is still in the future (viable options only).
- After ordering, re-check the tracker page (`browser.open` the order URL, or a `cron` reminder) and alert if the ETA slips by more than ~10 minutes, especially with a hard deadline (calendar event checked via `connector_google_calendar.list_events` / `get_event`).
