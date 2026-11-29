# Paperless-ngx API usage

Verified against Paperless-ngx 3.5.1 (API v10) via its OpenAPI schema (`/api/schema/`).
The client sends `Accept: application/json; version=N` with `N = min(server, 10)`; the server's
maximum comes from the `X-Api-Version` response header. Servers below API v5 are rejected.

| Purpose | Endpoint |
|---|---|
| Login (password → token) | `POST /api/token/` |
| SSO provider discovery | `GET /accounts/login/` (HTML: django-allauth renders one form per provider, `POST /accounts/<type>/<id>/login/`) |
| SSO token retrieval | `GET /api/profile/` (`auth_token`, with the session cookie from the WebView); `POST /api/profile/generate_auth_token/` only if the user has no token yet |
| Probe / user | `GET /api/ui_settings/` (+ `X-Api-Version`, `X-Version`) |
| Statistics | `GET /api/statistics/` |
| List, filter, search | `GET /api/documents/` (`query`, `title_content`, `tags__id__all`, `is_in_inbox`, `modified__gt`, `ordering`, `page`, `page_size`, `fields`, `truncate_content`) |
| Document CRUD | `GET/PATCH/DELETE /api/documents/{id}/` |
| Files | `GET /api/documents/{id}/download/` (`?original=true`), `/thumb/`, `/metadata/`, `/suggestions/`, `/history/`, `/notes/` |
| Bulk edit | `POST /api/documents/bulk_edit/` (returns `task_id` in v10) |
| Upload | `POST /api/documents/post_document/` (multipart) → task id |
| Task status | `GET /api/tasks/?task_id=` (v10 format and legacy format are both parsed) |
| Labels | `/api/tags/`, `/correspondents/`, `/document_types/`, `/storage_paths/` |
| Autocomplete | `GET /api/search/autocomplete/` |
| Share links | `POST /api/share_links/` |
| Trash (≥2.10) | `GET/POST /api/trash/` |

Compatibility notes: `created` is a date-time before API v9 and a date afterwards (both parsed);
search highlights use `<b>` (3.x) or `<span class="match">`; history/trash/share links are optional
and degrade gracefully (404/403).
