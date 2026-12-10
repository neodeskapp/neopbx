package console

// GET /api/health/beta needs no sign-in, like /api/health.
func init() { publicRoutes["GET /api/health/beta"] = true }
