# UUID action ids on the FlowKit 1.2.68 guest

Read this before shipping any session that still calls an `ActionID` UUID from
`Sources/WasmClient/Models/Common.swift`, or when a call fails with
`No provider found for action <uuid>` / `noProviderFound`.

**Most UUID actions are unverified on the 1.2.68 guest (open).**
Guest `9708c10` (FlowKit `1.2.68-27.2-ffi`) dropped at least the upload (`c3f5a7b9…`),
chat (`5e1ab91a…`) and suggest (`b2d4e6f8…`) UUIDs; those three now call method routes
(4.3.4–4.3.5) and work on device (app761). Every other session in the table below still
passes a UUID and has not been run against this guest. `flow-kit-example` (57f96a9) uses
no UUID action at all, only `asyncify.<pkg>.<Service>/<Method>` routes.
Evidence: app761 scan failed with `No provider found for action c3f5a7b9…` until upload
moved to `asyncify.blobstore.BlobstoreService/Upload`.
Bound: a UUID that still resolves today may be removed by the next guest — migrate rather
than wait for the failure. The table pairs ids to routes by name; confirm each route's
request/response types in the example before switching.

| `ActionID` (Common.swift) | Method route in flow-kit-example |
|---|---|
| `chat` | `asyncify.openai.OpenAIService/Chat` — chat sessions already migrated |
| `listModels`, `createModel`, `providerInit` | `OpenAIService/ListModels`, `/CreateModel`, `/Init` |
| `tts` | `OpenAIService/Tts` |
| `scan`, `visualSearch`, `shopping`, `describe` | `asyncify.vision.VisionService/Scan`, `/VisualSearch`, `/Shopping`, `/Describe` |
| `autoSuggestion`, `enhance`, `removeBg`, `erase`, `sky`, `skinBeauty`, `tryOn`, `clothes` | `asyncify.inpaint.InpaintService/AutoSuggestion`, `/Enhance`, `/RemoveBg`, `/Erase`, `/Sky`, `/SkinBeauty`, `/TryOn`, `/Clothes` |
| `aiartNormal`, `aiartVideo` | `asyncify.aiart.AiartService/Normal`, `/Video` |
| `searchPhotos`, `photoVisualSearch` | `asyncify.visual.VisualService/SearchPhotos`, `/PhotoVisualSearch` |
| `listMedia` | `asyncify.blobstore.BlobstoreService/ListMedia` |
| `interiorDesign` … `planToImage` (12 ids) | `asyncify.homedecor.HomedecorService/Interior`, `/Exterior`, `/Garden`, `/Paint`, `/Replace`, `/Floor`, `/Reference`, `/Staging`, `/Declutter`, `/FloorPlan`, `/PlanToImage` |
| `lsWebpage` … `lsLiveEvents` | `asyncify.livescore.WebpageLivescoreService/WebpageById`, `/Upcoming`, `/ScoresByDate`, `/MatchDetail`, `/CompetitionDetail`, `/TeamDetail`, `/LiveEvents` |
| `submitSurvey`, `notificationSettings` | `asyncify.user.UserService/SubmitSurvey`, `/GetNotificationSettings` |
| `discover`, `details`, `tracks`, `search`, `lyrics`, `related`, `musicSuggestion` | **none** — music has no route in the example; ask the FlowKit owner |
| `aiartStamp` | **none** — the example has only `Normal` and `Video` |

How the three working migrations were done (follow the same shape):
- one-shot calls: `instance.run(method: <route>, providerId: "", args:)` and decode the
  response type the example decodes (`Sessions/Blobstore.swift`, `Sessions/Suggest.swift`);
- streamed calls: `create(providerId:actionId: <route>)` and always drain the SSE stream
  (`Sessions/Chat.swift`);
- when the route serves several providers, pin the provider the example pins (chat maps the
  model to its `provider_id` from `ListModels`), never an empty id that lets the guest rotate.

Next:
- Move each session above to its route, one domain per release, verifying it on a device
  against guest `9708c10`.
- Ask the FlowKit owner for the music and `aiartStamp` routes before touching them.
- `Suggest` returns an empty list for every provider on this guest; app761 falls back to a
  chat turn — report it with the routes question.
