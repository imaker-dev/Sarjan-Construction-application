# Authentication & MFA Integration Guide

> **Base URL:** `http://localhost:3000/api/v1`  
> **Source:** `src/modules/auth/routes.ts`, `src/modules/auth/service.ts`, `src/modules/auth/mfa.ts`

---

## 1. Overview & Flow

Sarjan Construction Backend uses JWT Bearer access tokens + rotating refresh tokens, with optional **Email OTP Multi-Factor Authentication (`EMAIL_OTP`)**.

- **OTP Validity:** `300` seconds (5 minutes)
- **Max Verification Attempts:** `3` attempts per OTP challenge (`jti`)
- **Resend Rate Limit:** `5` requests per `60` seconds per IP on `POST /auth/mfa/send-otp`

### Login + MFA Sequence

```mermaid
sequenceDiagram
    participant UI as Frontend
    participant API as Backend (/api/v1/auth)
    participant Mail as Email (MailService)

    UI->>API: POST /auth/login { loginId, password }
    alt MFA disabled
        API-->>UI: 200 { accessToken, refreshToken, tokenType: "Bearer", expiresIn, user }
    else MFA enabled (EMAIL_OTP)
        API->>Mail: Send 6-digit OTP to user email
        API-->>UI: 200 { mfaRequired: true, mfaToken, mfaType: "EMAIL_OTP", maskedEmail, expiresInSeconds: 300 }
        UI->>API: POST /auth/mfa/verify { mfaToken, code }
        API-->>UI: 200 { accessToken, refreshToken, tokenType: "Bearer", expiresIn, user }
    end
    UI->>API: GET /auth/me (Authorization: Bearer <accessToken>, x-company-id)
    API-->>UI: 200 Full user context (roles, permissions, delegations, operations, assignments)
```

---

## 2. Common Headers

- **Public endpoints** (`/auth/login`, `/auth/mfa/verify`, `/auth/mfa/send-otp`, `/auth/refresh`): No `Authorization` header required.
- **Authenticated endpoints** (`/auth/mfa/status`, `/auth/mfa/setup`, `/auth/mfa/enable`, `/auth/mfa/disable`, `/auth/change-password`, `/auth/logout`, `/auth/me`, `/profile`):
  ```http
  Authorization: Bearer <accessToken>
  ```
- **Tenant-scoped context** (recommended on `/auth/me` and `/profile`):
  ```http
  x-company-id: <company-uuid>
  ```

---

## 3. Authentication Endpoints

### 3.1 Login
`POST /api/v1/auth/login`

**Request Body:**
```json
{
  "loginId": "user@company.com",
  "password": "StrongPassword123"
}
```
- `loginId`: string (`1..320`)
- `password`: string (`1..512`)

**Response `200 OK` (MFA Not Enabled):**
```json
{
  "accessToken": "<jwt>",
  "refreshToken": "<opaque-token>",
  "tokenType": "Bearer",
  "expiresIn": 900,
  "role": "PROJECT_INCHARGE",
  "roles": ["PROJECT_INCHARGE"],
  "user": {
    "id": "uuid",
    "loginId": "user@company.com",
    "displayName": "Ramesh Patel",
    "employeeCode": "EMP-001",
    "companyId": "uuid",
    "companyCode": "ACME",
    "companyName": "Sarjan Construction Pvt. Ltd.",
    "isPlatform": false,
    "role": "PROJECT_INCHARGE",
    "roles": ["PROJECT_INCHARGE"],
    "operations": ["PETTY_CASH_REQUEST_SUBMIT"]
  }
}
```

**Response `200 OK` (MFA Enabled — Challenge Required):**
```json
{
  "mfaRequired": true,
  "mfaToken": "<short-lived-mfa-jwt>",
  "mfaType": "EMAIL_OTP",
  "maskedEmail": "us***@company.com",
  "expiresInSeconds": 300
}
```

---

### 3.2 Verify MFA OTP (Complete Login)
`POST /api/v1/auth/mfa/verify`

**Request Body:**
```json
{
  "mfaToken": "<mfaToken-from-login>",
  "code": "482910"
}
```
- `code`: 6-character numeric string (`minLength: 6, maxLength: 6`)

**Response `200 OK`:** Same `TokenResponse` shape as `POST /auth/login` (`accessToken`, `refreshToken`, `tokenType`, `expiresIn`, `user`).

---

### 3.3 Resend MFA OTP
`POST /api/v1/auth/mfa/send-otp`  
Rate limited to **5 requests / 60s** per IP.

**Request Body:**
```json
{
  "mfaToken": "<mfaToken-from-login-or-setup>"
}
```

**Response `200 OK`:**
```json
{
  "mfaRequired": true,
  "mfaToken": "<new-mfa-jwt>",
  "mfaType": "EMAIL_OTP",
  "maskedEmail": "us***@company.com",
  "expiresInSeconds": 300
}
```

---

### 3.4 Refresh Access Token
`POST /api/v1/auth/refresh`

**Request Body:**
```json
{
  "refreshToken": "<current-refreshToken>"
}
```

**Response `200 OK`:** Returns a rotated `TokenResponse` (`accessToken` + new `refreshToken`). Always replace **both** tokens in client storage.

---

### 3.5 Logout
`POST /api/v1/auth/logout` *(Requires `Authorization: Bearer <accessToken>`)*

**Request Body:** None (`{}`)  
**Response `200 OK`:** `{}`

---

### 3.6 Change Password
`POST /api/v1/auth/change-password` *(Requires `Authorization: Bearer <accessToken>`)*

**Request Body:**
```json
{
  "currentPassword": "OldPassword123",
  "newPassword": "NewStrongPassword123"
}
```
- `newPassword`: `8..128` characters

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Password changed successfully"
}
```

---

## 4. MFA Management Endpoints (Authenticated User)

### 4.1 Get MFA Status
`GET /api/v1/auth/mfa/status` *(Requires `Authorization: Bearer <accessToken>`)*

**Response `200 OK`:**
```json
{
  "mfaEnabled": true,
  "mfaType": "EMAIL_OTP"
}
```
*(When disabled: `{ "mfaEnabled": false, "mfaType": null }`)*

---

### 4.2 Initiate MFA Setup (Send Verification OTP)
`POST /api/v1/auth/mfa/setup` *(Requires `Authorization: Bearer <accessToken>`)*

Sends a 6-digit verification OTP to the user's verified email before enabling MFA.

**Response `200 OK`:**
```json
{
  "mfaRequired": true,
  "mfaToken": "<setup-mfa-jwt>",
  "mfaType": "EMAIL_OTP",
  "maskedEmail": "us***@company.com",
  "expiresInSeconds": 300
}
```

---

### 4.3 Enable MFA
`POST /api/v1/auth/mfa/enable` *(Requires `Authorization: Bearer <accessToken>`)*

Supports two modes:
1. **Verified Setup Flow (Recommended):** Pass `{ "mfaToken": "...", "code": "123456" }` from `/auth/mfa/setup` to verify the OTP and enable MFA.
2. **Direct Enable:** Empty body `{}` enables `EMAIL_OTP` directly.

**Response `200 OK`:**
```json
{
  "success": true,
  "mfaEnabled": true,
  "mfaType": "EMAIL_OTP",
  "message": "Two-factor authentication enabled successfully"
}
```

---

### 4.4 Disable MFA
`POST /api/v1/auth/mfa/disable` *(Requires `Authorization: Bearer <accessToken>`)*

**Response `200 OK`:**
```json
{
  "success": true,
  "mfaEnabled": false,
  "message": "Two-factor authentication disabled"
}
```

---

## 5. Session Context & Profile Endpoints

### 5.1 Current User Context (`/auth/me`)
`GET /api/v1/auth/me` *(Requires `Authorization: Bearer <accessToken>`, optional `x-company-id`)*

Returns:
- `id`, `loginId`, `loginIdType`, `status`, `displayName`
- `employeeId`, `employeeCode`, `designation`, `tradeCategory`, `contactPhone`, `contactEmail`, `joiningDate`
- `company`: `{ id, code, name, isPlatform } | null`
- `role`, `roles[]`, `permissions[]`, `operations[]`
- `isCompanyScoped`, `delegations` (`siteCreate`, `siteUpdate`, `deptManage`, `placement`, `employeeOnboard`, `memberSuspend`, `memberExit`, `scheduleManage`, `version`)
- `assignments[]` (scoped role grants with `roleKey`, `scopeType`, `headOfficeId`, `projectId`, `siteId`)
- `departments[]`, `documents[]`

### 5.2 Aggregated Profile (`/profile`)
`GET /api/v1/profile` *(Requires `Authorization: Bearer <accessToken>`, optional `x-company-id`)*

Returns `principal` (including `mfaEnabled` and `mfaType`), `employee`, `company`, `primaryRole`, `roles[]`, `permissions[]`, `departments[]`, `assignments[]`, `attendance` (`hasActiveSession`, `activeSession`), `leaveBalances[]`, and `documents[]`.

---

## 6. Frontend Integration Rules & Notes

1. **Handle `mfaRequired` on Login:**
   - Do **not** assume `POST /auth/login` always returns `accessToken`.
   - Check `if (data.mfaRequired)` → store `data.mfaToken` in component state (not `localStorage`), show the 6-digit OTP input with `data.maskedEmail` and a `300s` countdown, and submit to `POST /auth/mfa/verify`.
2. **OTP Resend UX:**
   - Use `POST /auth/mfa/send-otp` with the current `mfaToken`, and update `mfaToken` with the newly returned `mfaToken` from the response.
   - Add a 30–60s UI cooldown button to avoid hitting the `5 req / 60s` rate limit.
3. **Enabling MFA in Profile/Settings:**
   - Call `POST /auth/mfa/setup` → open OTP modal → submit `{ mfaToken, code }` to `POST /auth/mfa/enable`.
   - Refresh `/auth/mfa/status` or `/profile` after enabling/disabling.
4. **Token Storage & Refresh:**
   - Store `accessToken` and `refreshToken`, attach `Authorization: Bearer <accessToken>` and `x-company-id` on API calls, and on `401` call `POST /auth/refresh` once (queuing concurrent requests) before redirecting to `/auth` if refresh fails.
5. **RBAC Gating:**
   - Always fetch `GET /auth/me` after login and gate routes/buttons using `permissions[]` and `delegations`, never hardcoded role assumptions.
