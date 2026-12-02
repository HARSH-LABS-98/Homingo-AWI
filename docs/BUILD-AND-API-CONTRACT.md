# AWI build and integration rules

## Frontend baseline

- Flutter and Dart only; no third-party runtime packages in the initial UI.
- All demo data is local and explicitly labelled.
- Case status transitions are local demo state, not server actions.
- No financial or external operational action is executed.
- Human approval remains required for consequential operations.

## Backend contract gate

Before implementing FastAPI routes, approve one OpenAPI specification containing:

- canonical resource names and route paths;
- HTTP methods and path/query parameters;
- request and response JSON examples;
- required, optional and nullable fields;
- enums and allowed state transitions;
- authentication and organisation scoping;
- consistent error response schema;
- idempotency and audit requirements for approved actions.

Flutter models and API clients must be generated from or tested against that specification. CI must validate the OpenAPI document and run contract tests before frontend integration.
