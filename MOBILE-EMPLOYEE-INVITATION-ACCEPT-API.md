# Mobile Guide: Employee Invitation Acceptance API

> **Base URL:** `http://localhost:3000/api/v1` (use your staging/production API base URL)  
> **Source:** `src/modules/platform/routes.ts`, `src/modules/platform/service.ts`, `src/modules/employee/access.ts`, `src/common/claim-url.ts`  
> **Related:** [Authentication & MFA Integration Guide](./AUTH-MFA-API.md)

---

## 1. Overview & Flow

When an Admin, Project Incharge, or Project Director invites an employee (`POST /api/v1/employees/:id/invite`), the backend creates a suspended user account (`Principal`), generates a **single-use 64-character hex claim token** valid for **24 hours**, and sends an invitation email containing:

- A deep-linkable URL: `<origin>/verify-employee?token=<64-hex-token>`
- The raw one-time claim code (for manual entry if the link is not opened)

The mobile app uses two **public (unauthenticated)** endpoints to verify the token and accept the invitation by setting a password, then signs the employee in via `POST /api/v1/auth/login`.

```mermaid
sequenceDiagram
    participant App as Mobile App
    participant API as Backend (/api/v1)

    Note over App: User taps /verify-employee?token=... link<br/>or enters claim code manually
    App->>API: GET /auth/claim/verify?token=<token>
    alt Token valid & unexpired
        API-->>App: 200 { valid: true, companyId, companyCode, companyName, adminLoginId, adminDisplayName, expiresAt }
        Note over App: Show companyName, employee name, email<br/>and "Set Password" form
        App->>API: POST /auth/claim { token, password }
        API-->>App: 200 { status: "CLAIMED" }
        App->>API: POST /auth/login { loginId: adminLoginId, password }
        API-->>App: 200 { accessToken, refreshToken, ... }
        App->>API: GET /auth/me (Authorization: Bearer <accessToken>, x-company-id: <companyId>)
        API-->>App: 200 User profile, roles & permissions
    else Token invalid, expired, or already used
        API-->>App: 401 { error: { code: "CLAIM_INVALID", message: "claim code is invalid, expired, or used" } }
        Note over App: Show error & ask user to request<br/>a resend from their manager/admin
    end
```

---

## 2. Important Rules for Mobile

1. **No `Authorization` header on claim endpoints:**  
   `GET /auth/claim/verify` and `POST /auth/claim` are public endpoints. Do not attach an old/expired Bearer token.
2. **Use `POST /auth/claim`, NOT `POST /auth/claim/onboard`:**  
   `/auth/claim/onboard` is only for initial company admin onboarding. Employees must only call `POST /auth/claim`.
3. **Rate Limiting:**  
   All `/auth/claim*` endpoints are rate-limited to **10 requests per 5 minutes** (`CLAIM_RATE_LIMIT`). Avoid auto-retrying on `401` or `429`.
4. **Single-use & 24-hour Expiry:**  
   Once `POST /auth/claim` succeeds, the token is permanently consumed. Resending an invite (`POST /employees/:id/invite/resend`) issues a new token and invalidates the previous one.
5. **Login is a separate step after claiming:**  
   `POST /auth/claim` activates the account and stores the Argon2id password hash, returning `{ "status": "CLAIMED" }`. It does **not** return JWT tokens — immediately call `POST /api/v1/auth/login` using `adminLoginId` from the verify response and the password the user just entered.
6. **Deep Link & Manual Token Handling:**  
   - Parse the `token` query parameter from `<origin>/verify-employee?token=<token>`.
   - If the user pastes a code manually, you can pass it directly; the backend trims whitespace, lowercases hex, and strips common prefixes like `token:`, `token=`, `token_`, or `token-`.

---

## 3. Endpoints

### 3.1 Verify Invitation Token

Validate the token before showing the password-creation screen and pre-fill the employee's name, email, and company name.

`GET /api/v1/auth/claim/verify?token=<token>`

**Query Parameters:**
| Name | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `token` | `string` | Yes | Raw 64-character hex claim token (`minLength: 1`) |

**Success Response (`200 OK`):**
```json
{
  "valid": true,
  "companyId": "511cb3d8-a756-4b02-b82f-2dcbec687400",
  "companyCode": "SARJAN-01",
  "companyName": "Sarjan Construction Pvt Ltd",
  "adminLoginId": "ramesh.patel@sarjan.com",
  "adminDisplayName": "Ramesh Patel",
  "expiresAt": "2026-12-02T09:16:00.000Z"
}
```

> **Note on field names:** Because `/auth/claim/verify` shares the claim-token response format with company onboarding, the employee's login email and display name are returned in `adminLoginId` and `adminDisplayName`. Display `adminDisplayName` as the employee's name and `adminLoginId` as their login email.

**Error Response (`401 Unauthorized`):**
```json
{
  "error": {
    "code": "CLAIM_INVALID",
    "message": "claim code is invalid, expired, or used"
  }
}
```

---

### 3.2 Accept Invitation (Set Password & Activate Account)

Consumes the claim token, hashes the password with Argon2id, activates the employee's login account (`SUSPENDED` -> `ACTIVE`), and records an `ACCOUNT_CLAIM_COMPLETED` audit event.

`POST /api/v1/auth/claim`

**Headers:**
```http
Content-Type: application/json
```

**Request Body:**
```json
{
  "token": "a1b2c3d4e5f6...",
  "password": "MyStrongPassword@123"
}
```

| Field | Type | Required | Notes |
| :--- | :--- | :--- | :--- |
| `token` | `string` | Yes | Raw claim token (`minLength: 1`) |
| `password` | `string` | Yes | Non-empty password (`minLength: 1` on schema; enforce strong password + confirmation in mobile UI) |

**Success Response (`200 OK`):**
```json
{
  "status": "CLAIMED"
}
```

**Possible Error Responses:**
| HTTP Status | Error Code / Type | When it happens | Recommended Mobile UX |
| :--- | :--- | :--- | :--- |
| `400` | Validation error | Empty `token` or `password` | Highlight form field |
| `401` | `CLAIM_INVALID` | Token is invalid, expired (>24h), already used, or the employee record was deactivated before claiming | Show `"This invitation link is invalid or expired. Please contact your manager to resend the invite."` |
| `429` | Rate limit exceeded | More than 10 requests in 5 minutes from the same IP | Show `"Too many attempts. Please wait a few minutes and try again."` |

---

### 3.3 Auto-Login After Accepting Invitation

Immediately after `POST /auth/claim` returns `200 { "status": "CLAIMED" }`, sign the user in:

1. Call `POST /api/v1/auth/login` with:
   ```json
   {
     "loginId": "<adminLoginId from /auth/claim/verify>",
     "password": "<password entered by employee>"
   }
   ```
2. Store `accessToken` and `refreshToken` securely (Keychain / EncryptedSharedPreferences).
3. Call `GET /api/v1/auth/me` with:
   ```http
   Authorization: Bearer <accessToken>
   x-company-id: <companyId from /auth/claim/verify>
   ```
4. Route the user to the mobile home/dashboard based on their returned roles and permissions.

*(See [AUTH-MFA-API.md](./AUTH-MFA-API.md) for login, MFA, token refresh, and `/auth/me` details.)*

---

## 4. Mobile Implementation Checklist

- [ ] Register deep link / Universal Link / App Link handler for `/verify-employee` and extract `token` query param.
- [ ] Provide a fallback **"Have an invite code?"** screen on the login page where an employee can paste/enter the token manually.
- [ ] Call `GET /api/v1/auth/claim/verify?token=...` on screen load; show a loading state and handle `401 CLAIM_INVALID` cleanly without showing the password form.
- [ ] Show `companyName`, `adminDisplayName`, and `adminLoginId` (read-only) above the **New Password** + **Confirm Password** inputs.
- [ ] Submit `POST /api/v1/auth/claim` with `{ token, password }`.
- [ ] On `{ "status": "CLAIMED" }`, automatically call `POST /api/v1/auth/login` and `GET /api/v1/auth/me`, then navigate into the authenticated app.
- [ ] Clear the raw `token` from app state/navigation history once claimed.
