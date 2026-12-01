# HMT app unit tests (Application project)

`hmt-app-unit-report.xml` is a JUnit report in the shape that
`flutter test --machine | tojunit` produces for the HMT Flutter packages.
Each test case names the design unit it exercises in a `tested-item-id`
property. That value is the git `itemId` of an SDD under
`clinician-portal/design/`. Ketryx links each automated result to that
Software Item Spec, and the result shows up in the trace matrix's
**Unit tests** column.

The `Unit tests` workflow (`.github/workflows/unit-tests.yml`) reports
this file to the Application project. It is triggered manually because
every run creates a Ketryx build, and builds cannot be deleted.
