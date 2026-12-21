# Live location socket contract

The API and admin use `@raad/shared`. The driver and parent apps use `LocationPing` from `raad_core` with the same JSON keys.

| Event             | Direction                | Argument       |
| ----------------- | ------------------------ | -------------- |
| `driver:location` | Driver → API             | `LocationPing` |
| `bus:join`        | Parent or admin → API    | Bus ID string  |
| `bus:leave`       | Parent or admin → API    | Bus ID string  |
| `bus:location`    | API → subscribed viewers | `LocationPing` |

Viewers subscribe with `bus:join` and unsubscribe with `bus:leave`, passing the bus ID without a prefix. The API uses one room per bus, `bus:<busId>`, and sends `bus:location` to that room. In TypeScript, `busRoom(busId)` builds the room name.

| `LocationPing` field | Wire value                                                            |
| -------------------- | --------------------------------------------------------------------- |
| `busId`              | Non-empty string                                                      |
| `lat`                | Latitude in degrees, from −90 to 90                                   |
| `lng`                | Longitude in degrees, from −180 to 180                                |
| `speed`              | Nonnegative metres per second, or `null` if unavailable               |
| `heading`            | Degrees clockwise from north, from 0 to 360, or `null` if unavailable |
| `accuracy`           | Nonnegative horizontal accuracy in metres                             |
| `recordedAt`         | UTC ISO 8601 timestamp of the phone's GPS fix, with a `Z` suffix      |

Include all seven keys, even when `speed` and `heading` are `null`. Use the Zod schema to validate incoming fixes at the API boundary. The Dart model keeps the timestamp as a string so decoding and re-encoding preserves its original precision.

The API accepts existing MongoDB bus IDs and drops fixes with accuracy above 100 metres. Each new latest fix is broadcast to the bus room before its MongoDB write. MongoDB stores the latest GeoJSON point in `[lng, lat]` order. A new viewer receives the last fix from Redis when it holds the latest record, or from MongoDB when Redis is disabled or its cache is stale.

MongoDB also archives valid fixes in the `pings` time-series collection with a 60-day expiry based on `recordedAt`. Valid fixes that arrive late are available for replay without moving the live marker backward. History uses a BSON date and a GeoJSON point in `[lng, lat]` order. Its metadata contains the bus ID and a null trip ID until trip tracking is implemented.

The Phase 1 location handlers run in development and test. P2-06 adds authenticated production access for drivers and viewers.
