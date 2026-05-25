Hong Kong Beauty Contest Voter REST API Design

1. 通用约定

Base URL:

```text
/api/v1
```

请求和响应均使用 JSON：

```http
Content-Type: application/json
Accept: application/json
```

认证方式：

本设计采用 Rails Cookie Session 保存登录态。注册成功或登录成功后，服务端写入 session，后续候选人列表、候选人详情和投票接口都依赖当前登录用户。

通用错误格式：

```json
{
  "errors": {
    "field_name": ["error message"]
  }
}
```

未登录访问受保护资源：

```http
401 Unauthorized
```

```json
{
  "errors": {
    "base": ["Please login first"]
  }
}
```

2. 发送手机验证码

`POST /api/v1/phone_verifications`

用于注册前发送香港手机号验证码。30 秒内不可重复发送。

Request:

```json
{
  "phone_verification": {
    "phone_number": "+85291234567",
    "purpose": "signup"
  }
}
```

Success Response:

```http
201 Created
```

```json
{
  "phone_verification": {
    "phone_number": "+85291234567",
    "purpose": "signup",
    "expires_in": 600,
    "resend_after": 30
  }
}
```

30 秒内重复发送：

```http
429 Too Many Requests
Retry-After: 30
```

```json
{
  "errors": {
    "base": ["Verification code was sent recently. Please try again later."]
  }
}
```

3. 注册

`POST /api/v1/voters`

注册成功后自动登录，并跳转到候选人列表页。

Request:

```json
{
  "voter": {
    "username": "alice2026",
    "phone_number": "+85291234567",
    "verification_code": "123456",
    "gender": "female",
    "year_of_birth": 2001,
    "password": "secret123",
    "password_confirmation": "secret123"
  }
}
```

Success Response:

```http
201 Created
```

```json
{
  "voter": {
    "id": 1,
    "username": "alice2026",
    "phone_number": "+85291234567",
    "gender": "female",
    "year_of_birth": 2001
  }
}
```

Validation Error:

```http
422 Unprocessable Entity
```

```json
{
  "errors": {
    "username": ["is too short"],
    "phone_number": ["has already been taken"],
    "verification_code": ["is invalid"]
  }
}
```

4. 登录

`POST /api/v1/session`

Request:

```json
{
  "session": {
    "username": "alice2026",
    "password": "secret123"
  }
}
```

Success Response:

```http
200 OK
```

```json
{
  "voter": {
    "id": 1,
    "username": "alice2026",
    "phone_number": "+85291234567",
    "gender": "female",
    "year_of_birth": 2001
  }
}
```

Login Error:

```http
401 Unauthorized
```

```json
{
  "errors": {
    "base": ["Invalid username or password"]
  }
}
```

5. 登出

`DELETE /api/v1/session`

Success Response:

```http
204 No Content
```

6. 候选人列表

`GET /api/v1/candidates?page=1`

说明：

- 每页 20 位候选人。
- 共 100 位候选人时 total_pages 为 5。
- 响应中包含当前登录用户的投票状态。
- 排序使用 display_order ASC，保证分页稳定。

Success Response:

```http
200 OK
```

```json
{
  "candidates": [
    {
      "id": 1,
      "name": "Candidate 1",
      "age": 23,
      "video_url": "https://example.com/videos/1",
      "thumbnail_url": "https://example.com/images/1/thumb.jpg",
      "voting": {
        "has_voted": false,
        "voted_for_candidate": false,
        "can_vote": true
      }
    }
  ],
  "meta": {
    "page": 1,
    "per_page": 20,
    "total_pages": 5,
    "total_count": 100
  }
}
```

7. 单个候选人详情

`GET /api/v1/candidates/:id`

Success Response:

```http
200 OK
```

```json
{
  "candidate": {
    "id": 1,
    "name": "Candidate 1",
    "age": 23,
    "video_url": "https://example.com/videos/1",
    "introduction_html": "<p>Candidate introduction...</p>",
    "pictures": [
      {
        "id": 101,
        "position": 1,
        "thumbnail_url": "https://example.com/images/1/thumb_1.jpg",
        "image_url": "https://example.com/images/1/full_1.jpg"
      }
    ],
    "voting": {
      "has_voted": false,
      "voted_for_candidate": false,
      "can_vote": true
    }
  }
}
```

Not Found:

```http
404 Not Found
```

```json
{
  "errors": {
    "base": ["Candidate not found"]
  }
}
```

8. 投票

`POST /api/v1/votes`

Request:

```json
{
  "vote": {
    "candidate_id": 1
  }
}
```

Success Response:

```http
201 Created
```

```json
{
  "vote": {
    "id": 1001,
    "candidate_id": 1,
    "created_at": "2026-05-08T10:00:00+08:00"
  },
  "candidate": {
    "id": 1,
    "name": "Candidate 1",
    "voting": {
      "has_voted": true,
      "voted_for_candidate": true,
      "can_vote": false
    }
  }
}
```

重复投票：

```http
422 Unprocessable Entity
```

```json
{
  "errors": {
    "base": ["You have already voted in this contest"]
  }
}
```

候选人不存在：

```http
404 Not Found
```

```json
{
  "errors": {
    "base": ["Candidate not found"]
  }
}
```

比赛未开放投票：

```http
422 Unprocessable Entity
```

```json
{
  "errors": {
    "contest": ["is not open for voting"]
  }
}
```

9. Rails Routes 示例

```ruby
namespace :api do
  namespace :v1 do
    resources :phone_verifications, only: [:create]
    resources :voters, only: [:create]
    resource :session, only: [:create, :destroy]
    resources :candidates, only: [:index, :show]
    resources :votes, only: [:create]
  end
end
```

10. API 设计说明

1. `POST /phone_verifications` 表示创建一个验证码发送请求，比 `/send_sms_code` 更符合资源风格。
2. `session` 使用 singular resource，登录对应 create，登出对应 destroy。
3. 候选人列表和详情都返回 voting 对象，直接支持页面按钮状态变化。
4. 投票接口使用 `POST /votes` 创建投票记录，数据库唯一索引保证并发情况下不会重复投票。
