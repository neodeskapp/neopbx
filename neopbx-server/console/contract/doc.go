// Package contract is the black-box contract suite of the server's HTTP
// API. It sends requests to a running server, compares the answers with
// recorded goldens and checks every answer against openapi.json.
//
// The suite talks to a base URL (CONTRACT_URL) and imports nothing from
// the console; the route list is openapi.json. It has two layers. The
// matrix (RunMatrix) sends one placeholder request per route for every
// role and signed out. The cases (RunCases) are hand-written requests,
// registered per route group with Group from files named
// cases_<group>_test.go. CheckCoverage asks that every route has both: a
// matrix line or a reason it has none, and a case or a reason it has none.
//
// Every answer the suite gets is checked against the response schema of
// its operation in openapi.json (schema.go), and every JSON body a case
// sends against the operation's request schema. The goldens are checked
// against openapi.json without a server too (TestGoldenAnswersFollowTheirSchema).
//
// The tests that need a server are behind the build tag "contract"
// (suite_test.go and the cases files). Everything else, and its unit tests,
// builds without the tag. docs/contract-tests.md says how to run, record
// and read the suite.
package contract
