// Package kit is what every route group builds on: the route table, the
// guards, the request accessors, the answers and Deps, the bundle of
// services a group gets.
//
// # A route group
//
// A group is one package under console/routes with a Register function
// that lists its routes with their guards:
//
//	// Package extensions holds the extensions of the phone system.
//	package extensions
//
//	type handlers struct{ d *kit.Deps }
//
//	// Register adds the group's routes.
//	func Register(d *kit.Deps) {
//		h := &handlers{d: d}
//		d.Router.Get("/api/extensions", h.list, d.RequirePermission("extension.view"))
//		d.Router.Post("/api/extensions", h.create, d.RequirePermission("extension.edit"))
//	}
//
//	func (h *handlers) create(w http.ResponseWriter, r *http.Request) {
//		var in struct {
//			Number string `json:"number"`
//			Name   string `json:"name"`
//		}
//		if !kit.Bind(w, r, &in) { // 400 invalid_body already answered
//			return
//		}
//		if in.Number == "" {
//			kit.FailCode(w, r, http.StatusBadRequest, kit.T(r, "extensions.number_required", nil), "number_required")
//			return
//		}
//		id, err := h.d.Store.Insert(r.Context(), `INSERT INTO extensions (number, name) VALUES (?, ?)`, in.Number, in.Name)
//		if err != nil {
//			kit.FailCode(w, r, http.StatusInternalServerError, kit.T(r, "api_errors.internal", nil), "internal")
//			return
//		}
//		kit.Created(w, r, created{ID: id})
//	}
//
// The group is switched on by one line in console/routes.go, and every
// route it adds goes into openapi/openapi.json in the same change (the
// test there compares both ways).
//
// # Routes
//
// Patterns are http.ServeMux patterns: {name} is one path segment, read
// with r.PathValue("name"); {name...} at the end is the rest. The most
// specific pattern wins. A GET route answers HEAD too. A path that only
// other methods have is answered 405 with Allow.
//
// # Answers
//
// Every JSON answer has the envelope
//
//	{"success":true,"data":...}
//	{"success":false,"error":"<sentence in the request language>","code":"<stable_code>"}
//
// kit.OK, kit.Created, kit.Fail and kit.FailCode write it. Every JSON
// answer gets an ETag, 304 for a request that names it, and gzip from 1
// KB. Lists answer a kit.Page (items, total, limit, offset) and read
// their parameters with kit.PageParams. Times in answers are httpx.Time
// (RFC 3339 UTC with milliseconds).
//
// # Who asks
//
// kit.Who(r) is the identity the sign-in step set, nil for nobody. The
// guards d.RequireAuth and d.RequirePermission(p) refuse with 401, 403 or
// 503 (guards.go). Until the sign-in part exists nobody is signed in, so
// guarded routes answer 401.
//
// # Texts
//
// kit.T(r, key, vars) is the text of key in the request language, with
// English and then the key as fallbacks; kit.TN is the same for count
// texts. Every text a person reads comes from the language files.
package kit
