# Localizer changelog

## 2026-12-26

- Translate first-run progress notices and the consumer list for each recipient. Server logs remain in English.
- Load the six `Localizer` phrases from [Call Vote Manager](../../plugins/callvote_manager/translations/callvote_manager.phrases.txt) before constructing `Localizer`. Recompile consumers with the updated include and install the matching translation files. Call Vote Manager 2.2.27 includes this change.
