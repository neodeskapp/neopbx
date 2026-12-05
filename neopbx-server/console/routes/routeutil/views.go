package routeutil

import (
	"context"
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// Membership is an account's place in a department.
type Membership struct {
	DepartmentID   string `json:"department_id"`
	DepartmentName string `json:"department_name"`
	Role           string `json:"role"`
	RoleLabel      string `json:"role_label"`
}

// User is an account as the API answers it. It never holds a password
// hash, a second-factor secret or recovery codes.
type User struct {
	ID             string `json:"id"`
	Username       string `json:"username"`
	DisplayName    string `json:"display_name"`
	Email          string `json:"email"`
	FirstName      string `json:"first_name"`
	LastName       string `json:"last_name"`
	Language       string `json:"language"`
	TimeZone       string `json:"time_zone"`
	Formats        string `json:"formats"`
	Clock          string `json:"clock"`
	Status         string `json:"status"`
	IdentitySource string `json:"identity_source"`
	// IdentityProviderID and IdentityProviderName name the OpenID Connect
	// provider of an oidc account; both "" for other accounts.
	IdentityProviderID   string       `json:"identity_provider_id"`
	IdentityProviderName string       `json:"identity_provider_name"`
	SystemRole           string       `json:"system_role"`
	SystemRoleLabel      string       `json:"system_role_label"`
	SecondFactor         string       `json:"second_factor"`
	HasPassword          bool         `json:"has_password"`
	Memberships          []Membership `json:"memberships"`
	LastSignInAt         *httpx.Time  `json:"last_sign_in_at"`
	PasswordChangedAt    *httpx.Time  `json:"password_changed_at"`
	DisabledAt           *httpx.Time  `json:"disabled_at"`
	CreatedAt            httpx.Time   `json:"created_at"`
	UpdatedAt            httpx.Time   `json:"updated_at"`
}

// RoleLabel is a role's name for people: a built-in role's in the request
// language, a custom role's own, "" for none.
func RoleLabel(ctx context.Context, r *http.Request, q store.Querier, key string) string {
	if key == "" {
		return ""
	}
	if _, ok := auth.BuiltIn(key); ok {
		return kit.T(r, "server.roles."+key, nil)
	}
	var name string
	if err := q.QueryRow(ctx, `SELECT name FROM custom_roles WHERE key = ?`, key).Scan(&name); err != nil {
		return key
	}
	return name
}

// UserOf builds the view of an account with its memberships.
func UserOf(ctx context.Context, r *http.Request, q store.Querier, a authn.Account) (User, error) {
	u := User{
		ID: IDText(a.ID), Username: a.Username, DisplayName: a.DisplayName(), Email: a.Email,
		FirstName: a.FirstName, LastName: a.LastName, Language: a.Language, TimeZone: a.TimeZone,
		Formats: a.Formats, Clock: a.Clock, Status: a.Status, IdentitySource: a.IdentitySource,
		SystemRole: a.SystemRole, SystemRoleLabel: RoleLabel(ctx, r, q, a.SystemRole),
		SecondFactor: a.SecondFactor, HasPassword: a.PasswordHash != "", Memberships: []Membership{},
		LastSignInAt: Pointer(a.LastSignInAt), PasswordChangedAt: Pointer(a.PasswordChangedAt),
		DisabledAt: Pointer(a.DisabledAt), CreatedAt: a.CreatedAt, UpdatedAt: a.UpdatedAt,
	}
	if a.IdentityProviderID > 0 {
		u.IdentityProviderID = IDText(a.IdentityProviderID)
		if err := q.QueryRow(ctx, `SELECT name FROM oidc_providers WHERE id = ?`, a.IdentityProviderID).Scan(&u.IdentityProviderName); err != nil {
			u.IdentityProviderName = ""
		}
	}
	rows, err := q.Query(ctx, `SELECT m.department_id, d.name, m.role FROM memberships m JOIN departments d ON d.id = m.department_id
		WHERE m.account_id = ? ORDER BY lower(d.name), d.id`, a.ID)
	if err != nil {
		return User{}, err
	}
	var list []Membership
	for rows.Next() {
		var id int64
		var m Membership
		if err := rows.Scan(&id, &m.DepartmentName, &m.Role); err != nil {
			rows.Close()
			return User{}, err
		}
		m.DepartmentID = IDText(id)
		list = append(list, m)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return User{}, err
	}
	for i := range list {
		list[i].RoleLabel = RoleLabel(ctx, r, q, list[i].Role)
	}
	if list != nil {
		u.Memberships = list
	}
	return u, nil
}
