# AutoPost Pro - Technical Architecture & API Specification

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Frontend (PWA)                           │
│            autopost-professional.html                       │
│     (What you have - ready for backend connection)          │
└──────────────────────────┬──────────────────────────────────┘
                           │
                    HTTPS REST API
                           │
┌──────────────────────────▼──────────────────────────────────┐
│                 Backend Server Layer                         │
│  Node.js/Express (or Python/Flask, Go, etc.)               │
│                                                              │
│  ├── Authentication Service                                │
│  │   ├── User signup/login (JWT tokens)                   │
│  │   ├── Email verification                               │
│  │   └── Password reset                                   │
│  │                                                          │
│  ├── User Management Service                               │
│  │   ├── Profile management                               │
│  │   ├── Subscription/plan management                     │
│  │   └── API keys for clients                             │
│  │                                                          │
│  ├── Client Management Service                             │
│  │   ├── Create/read/update/delete clients                │
│  │   ├── Client permissions & access control              │
│  │   └── Client analytics aggregation                     │
│  │                                                          │
│  ├── Post Management Service                               │
│  │   ├── Create/schedule/publish posts                    │
│  │   ├── Media upload & storage (S3)                      │
│  │   ├── Post history & analytics                         │
│  │   └── Draft/template management                        │
│  │                                                          │
│  ├── AI Service                                            │
│  │   ├── OpenAI/Claude API integration                    │
│  │   ├── Caption generation with platform awareness       │
│  │   ├── Hashtag optimization                             │
│  │   └── Multi-language support                           │
│  │                                                          │
│  └── Social Media Service                                   │
│      ├── Instagram Graph API (Meta)                        │
│      ├── Facebook API                                      │
│      ├── Twitter API v2 (X)                               │
│      ├── Pinterest API                                     │
│      └── OAuth token management                            │
│                                                              │
└──────────┬──────────────┬──────────────┬───────────────────┘
           │              │              │
      ┌────▼────┐    ┌────▼────┐   ┌────▼────┐
      │ Database │    │  Redis  │   │   S3    │
      │PostgreSQL│    │ (Cache) │   │ (Media) │
      └─────────┘    └────────┘   └────────┘
           │
      ┌────▼────────────────────┐
      │  External APIs           │
      ├────────────────────────┤
      │ • OpenAI (Captions)    │
      │ • Instagram Graph API  │
      │ • Facebook API         │
      │ • Twitter API          │
      │ • Pinterest API        │
      │ • Stripe (Payments)    │
      │ • Sendgrid (Email)     │
      └────────────────────────┘
```

---

## 📋 API Endpoints (REST)

### Authentication

```
POST /api/auth/register
{
  "email": "user@example.com",
  "password": "securePassword123",
  "name": "John Doe"
}
→ { token: "jwt...", user: {...} }

POST /api/auth/login
{
  "email": "user@example.com",
  "password": "securePassword123"
}
→ { token: "jwt...", user: {...} }

POST /api/auth/logout
(requires auth header)
→ { success: true }

POST /api/auth/refresh-token
(requires auth header with refresh token)
→ { token: "new-jwt..." }

POST /api/auth/password-reset
{
  "email": "user@example.com"
}
→ { success: true, message: "Reset email sent" }

POST /api/auth/password-reset-confirm
{
  "token": "reset-token",
  "newPassword": "newPassword123"
}
→ { success: true }
```

---

### User Management

```
GET /api/users/me
(requires auth header)
→ {
  "id": "user_123",
  "email": "user@example.com",
  "name": "John Doe",
  "plan": "professional",
  "createdAt": "2024-01-15"
}

PUT /api/users/me
(requires auth header)
{
  "name": "John Updated",
  "preferences": { "language": "en" }
}
→ { success: true, user: {...} }

GET /api/users/me/stats
(requires auth header)
→ {
  "totalPosts": 127,
  "activeClients": 8,
  "platformsConnected": 4,
  "postsThisMonth": 42,
  "avgEngagement": 0.045
}

GET /api/users/me/subscription
(requires auth header)
→ {
  "plan": "professional",
  "monthlyPrice": 19,
  "postsLimit": 500,
  "clientsLimit": 5,
  "platformsLimit": 4,
  "nextBillingDate": "2024-02-15",
  "autoRenewal": true
}
```

---

### Clients Management

```
GET /api/clients
(requires auth header)
→ [
  {
    "id": "client_123",
    "name": "Tech Store",
    "icon": "🛍️",
    "postsCount": 42,
    "platformsConnected": ["instagram", "facebook"],
    "lastUpdated": "2024-01-20T14:30:00Z"
  }
]

POST /api/clients
(requires auth header)
{
  "name": "New Client",
  "icon": "🎨"
}
→ { id: "client_new", ...}

GET /api/clients/:clientId
(requires auth header)
→ { id, name, icon, postsCount, platforms, ... }

PUT /api/clients/:clientId
(requires auth header)
{
  "name": "Updated Name"
}
→ { success: true }

DELETE /api/clients/:clientId
(requires auth header)
→ { success: true }

GET /api/clients/:clientId/posts
(requires auth header)
?limit=20&offset=0
→ [
  {
    "id": "post_123",
    "caption": "Check out our latest...",
    "platforms": ["instagram", "facebook"],
    "scheduledFor": "2024-01-21T10:00:00Z",
    "status": "scheduled",
    "mediaUrls": ["https://..."],
    "createdAt": "2024-01-20"
  }
]

POST /api/clients/:clientId/connect-platform
(requires auth header)
{
  "platform": "instagram",
  "accessToken": "...",
  "accountId": "..."
}
→ { success: true }
```

---

### Posts Management

```
POST /api/posts
(requires auth header)
{
  "clientId": "client_123",
  "caption": "Amazing new product...",
  "platforms": ["instagram", "facebook"],
  "mediaUrls": ["https://..."],
  "scheduledFor": "2024-01-21T10:00:00Z",
  "isDraft": false
}
→ {
  "id": "post_abc123",
  "status": "scheduled",
  "scheduledFor": "2024-01-21T10:00:00Z",
  "platforms": ["instagram", "facebook"]
}

GET /api/posts
(requires auth header)
?clientId=client_123&limit=20
→ [{ id, caption, platforms, status, scheduledFor, ... }]

GET /api/posts/:postId
(requires auth header)
→ { id, caption, platforms, status, mediaUrls, analytics, ... }

PUT /api/posts/:postId
(requires auth header)
{
  "caption": "Updated caption",
  "scheduledFor": "2024-01-22T10:00:00Z"
}
→ { success: true, post: {...} }

DELETE /api/posts/:postId
(requires auth header)
→ { success: true }

POST /api/posts/:postId/publish
(requires auth header)
→ {
  "success": true,
  "platforms": {
    "instagram": { "success": true, "postId": "..." },
    "facebook": { "success": true, "postId": "..." }
  }
}

GET /api/posts/:postId/analytics
(requires auth header)
→ {
  "instagram": {
    "likes": 234,
    "comments": 12,
    "shares": 3,
    "reach": 1200,
    "impressions": 2100
  },
  "facebook": { ... }
}
```

---

### AI Caption Generation

```
POST /api/ai/generate-caption
(requires auth header)
{
  "platform": "instagram",
  "productName": "Blue Running Shoes",
  "productDescription": "Comfortable, lightweight...",
  "category": "footwear",
  "tone": "casual",
  "includeHashtags": true,
  "language": "en"
}
→ {
  "caption": "Step into comfort! Our new Blue Running Shoes... 🏃‍♂️🔥 #running #shoes...",
  "hashtags": ["#running", "#shoes", "#comfort", ...],
  "characterCount": 145
}

POST /api/ai/generate-variations
(requires auth header)
{
  "productName": "Blue Running Shoes",
  "tones": ["casual", "professional", "funny"]
}
→ {
  "variations": [
    { "tone": "casual", "caption": "..." },
    { "tone": "professional", "caption": "..." },
    { "tone": "funny", "caption": "..." }
  ]
}
```

---

### Media Upload

```
POST /api/media/upload
(requires auth header)
(multipart/form-data)
Files: [image/video files]
→ {
  "files": [
    {
      "id": "media_123",
      "url": "https://storage.example.com/...",
      "type": "image",
      "size": 245000,
      "dimensions": { "width": 1080, "height": 1080 }
    }
  ]
}

POST /api/media/optimize
(requires auth header)
{
  "mediaId": "media_123",
  "platform": "instagram",
  "quality": "high"
}
→ {
  "optimizedUrl": "https://...",
  "dimensions": { "width": 1080, "height": 1080 }
}

DELETE /api/media/:mediaId
(requires auth header)
→ { success: true }
```

---

### Analytics & Reports

```
GET /api/analytics/dashboard
(requires auth header)
?period=month
→ {
  "totalPosts": 127,
  "totalEngagement": 1234,
  "averageEngagementRate": 0.045,
  "topPerformingPost": { id, engagement, ... },
  "platformBreakdown": {
    "instagram": { posts: 42, engagement: 500 },
    "facebook": { posts: 35, engagement: 300 }
  }
}

GET /api/analytics/client/:clientId
(requires auth header)
→ { clientName, totalPosts, engagement, ... }

GET /api/analytics/posts
(requires auth header)
?sort=engagement&limit=10
→ [{ id, caption, platform, engagement, createdAt, ... }]

POST /api/analytics/export
(requires auth header)
{
  "format": "csv",
  "startDate": "2024-01-01",
  "endDate": "2024-01-31"
}
→ { downloadUrl: "https://..." }
```

---

### Payments & Subscriptions

```
GET /api/payments/plans
(no auth required)
→ [
  {
    "id": "starter",
    "name": "Starter",
    "price": 0,
    "features": [...]
  },
  {
    "id": "professional",
    "name": "Professional",
    "price": 19,
    "features": [...]
  }
]

POST /api/payments/create-checkout
(requires auth header)
{
  "planId": "professional"
}
→ {
  "sessionId": "cs_...",
  "checkoutUrl": "https://checkout.stripe.com/..."
}

POST /api/payments/webhook
(Stripe webhook - no auth needed)
{
  "event": "charge.succeeded",
  "data": {...}
}
→ { success: true }

GET /api/payments/invoices
(requires auth header)
→ [
  {
    "id": "inv_123",
    "amount": 19,
    "date": "2024-01-15",
    "status": "paid",
    "downloadUrl": "..."
  }
]

POST /api/payments/cancel-subscription
(requires auth header)
→ { success: true, cancelDate: "2024-02-15" }

POST /api/payments/update-payment-method
(requires auth header)
{
  "stripeToken": "tok_..."
}
→ { success: true }
```

---

## 🗄️ Database Schema

### Users Table
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  name VARCHAR(255),
  plan VARCHAR(50) DEFAULT 'starter', -- starter, professional, enterprise
  stripe_customer_id VARCHAR(255),
  subscription_status VARCHAR(50), -- active, cancelled, past_due
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  deleted_at TIMESTAMP
);
```

### Clients Table
```sql
CREATE TABLE clients (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id),
  name VARCHAR(255) NOT NULL,
  icon VARCHAR(10),
  description TEXT,
  website_url VARCHAR(500),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  deleted_at TIMESTAMP
);
```

### Posts Table
```sql
CREATE TABLE posts (
  id UUID PRIMARY KEY,
  client_id UUID NOT NULL REFERENCES clients(id),
  caption TEXT NOT NULL,
  platforms JSONB, -- ["instagram", "facebook", "twitter"]
  status VARCHAR(50), -- draft, scheduled, published, failed
  scheduled_for TIMESTAMP,
  published_at TIMESTAMP,
  is_draft BOOLEAN DEFAULT true,
  metadata JSONB, -- any additional data
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  deleted_at TIMESTAMP
);
```

### Media Table
```sql
CREATE TABLE media (
  id UUID PRIMARY KEY,
  post_id UUID REFERENCES posts(id),
  user_id UUID NOT NULL REFERENCES users(id),
  file_url VARCHAR(500) NOT NULL,
  file_type VARCHAR(50), -- image, video, carousel
  storage_key VARCHAR(500),
  metadata JSONB,
  created_at TIMESTAMP DEFAULT NOW(),
  deleted_at TIMESTAMP
);
```

### Platform Connections Table
```sql
CREATE TABLE platform_connections (
  id UUID PRIMARY KEY,
  client_id UUID NOT NULL REFERENCES clients(id),
  platform VARCHAR(50), -- instagram, facebook, twitter, pinterest
  access_token VARCHAR(500) NOT NULL ENCRYPTED,
  account_id VARCHAR(255),
  account_name VARCHAR(255),
  expires_at TIMESTAMP,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

### Analytics Table
```sql
CREATE TABLE post_analytics (
  id UUID PRIMARY KEY,
  post_id UUID NOT NULL REFERENCES posts(id),
  platform VARCHAR(50),
  likes INT DEFAULT 0,
  comments INT DEFAULT 0,
  shares INT DEFAULT 0,
  reach INT DEFAULT 0,
  impressions INT DEFAULT 0,
  engagement_rate FLOAT,
  collected_at TIMESTAMP DEFAULT NOW()
);
```

---

## 🔑 Environment Variables

Create `.env` file:
```bash
# Server
NODE_ENV=production
PORT=3000
API_URL=https://api.autopost.app

# Database
DATABASE_URL=postgresql://user:pass@localhost:5432/autopost_db

# Authentication
JWT_SECRET=your-super-secret-key
JWT_EXPIRE=7d
REFRESH_TOKEN_SECRET=another-secret-key

# Redis
REDIS_URL=redis://localhost:6379

# AWS S3 (Media Storage)
AWS_ACCESS_KEY_ID=your-access-key
AWS_SECRET_ACCESS_KEY=your-secret-key
AWS_REGION=us-east-1
AWS_S3_BUCKET=autopost-media

# OpenAI (AI Captions)
OPENAI_API_KEY=sk-...
OPENAI_MODEL=gpt-4

# Social Media APIs
INSTAGRAM_ACCESS_TOKEN=...
FACEBOOK_ACCESS_TOKEN=...
TWITTER_BEARER_TOKEN=...
PINTEREST_ACCESS_TOKEN=...

# OAuth Callbacks
INSTAGRAM_OAUTH_CALLBACK=https://api.autopost.app/oauth/instagram
FACEBOOK_OAUTH_CALLBACK=https://api.autopost.app/oauth/facebook
TWITTER_OAUTH_CALLBACK=https://api.autopost.app/oauth/twitter
PINTEREST_OAUTH_CALLBACK=https://api.autopost.app/oauth/pinterest

# Stripe (Payments)
STRIPE_SECRET_KEY=sk_live_...
STRIPE_PUBLISHABLE_KEY=pk_live_...
STRIPE_WEBHOOK_SECRET=whsec_...

# Email
SENDGRID_API_KEY=SG.xxxxx
SENDGRID_FROM_EMAIL=noreply@autopost.app

# Logging & Monitoring
SENTRY_DSN=https://...@sentry.io/...
LOG_LEVEL=info
```

---

## 🚀 Development Stack (Recommended)

### Backend
```
Language: Node.js (JavaScript/TypeScript)
Framework: Express.js or NestJS
Database: PostgreSQL + Redis
ORM: Prisma or TypeORM
API Style: REST (or GraphQL if needed)
```

### Setup Command
```bash
# Clone and setup
git clone repo
cd backend
npm install

# Create .env file and configure
cp .env.example .env

# Initialize database
npx prisma migrate dev

# Start development server
npm run dev

# Run tests
npm test

# Build for production
npm run build
npm start
```

### Frontend Connection
```javascript
// In autopost-professional.html, add:
const API_BASE_URL = 'https://api.autopost.app';
const AUTH_TOKEN = localStorage.getItem('authToken');

// Use fetch for all API calls
async function fetchAPI(endpoint, options = {}) {
  const response = await fetch(`${API_BASE_URL}${endpoint}`, {
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${AUTH_TOKEN}`,
      ...options.headers
    },
    ...options
  });
  
  if (!response.ok) {
    throw new Error(`API Error: ${response.statusText}`);
  }
  
  return response.json();
}
```

---

## 📊 Rate Limiting

```javascript
// Prevent API abuse
// Per user: 100 requests per minute
// Per IP: 1000 requests per minute
// Per endpoint: vary based on resource

Example error:
{
  "error": "Rate limit exceeded",
  "retryAfter": 60,
  "message": "Please try again in 60 seconds"
}
```

---

## 🔐 Security Best Practices

✅ **JWT Tokens**
- 15 minute expiry
- Refresh token rotation
- Secure httpOnly cookies

✅ **Data Encryption**
- OAuth tokens encrypted at rest
- TLS/HTTPS only
- Password hashing (bcrypt, salt rounds: 10)

✅ **Input Validation**
- All inputs validated & sanitized
- SQL injection prevention
- XSS protection

✅ **Rate Limiting**
- API endpoint rate limits
- Brute force protection
- DDoS mitigation

✅ **CORS**
```javascript
const corsOptions = {
  origin: ['https://autopost.app', 'https://app.autopost.app'],
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE']
};
```

---

## ✅ Testing Checklist

- [ ] All endpoints return correct status codes
- [ ] Authentication/authorization working
- [ ] Rate limiting enforced
- [ ] Error messages don't leak sensitive info
- [ ] Large file uploads handled
- [ ] Concurrent requests don't cause issues
- [ ] Social media posting actually works (test with real accounts)
- [ ] Payment flow completes (test mode)
- [ ] Analytics data aggregates correctly
- [ ] Webhooks processed in order
- [ ] Cascade deletes work properly
- [ ] Performance acceptable (< 200ms avg response)

---

## 📈 Scaling Considerations

As you grow beyond 1,000 users:
- Use database connection pooling
- Implement caching (Redis)
- Queue long-running jobs (Bull, Celery)
- Use CDN for media (CloudFront)
- Database replication & read replicas
- API gateway for routing
- Microservices if needed

---

*This specification is ready for a backend developer to build!*
