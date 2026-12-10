package console

// GET /api/health/alpha needs no sign-in, like /api/health.
func init() { publicRoutes["GET /api/health/alpha"] = true }
