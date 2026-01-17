# Edu-MR API Endpoints & Data Models

## Endpoints

### Authentication
- `POST /login` — Login with email, password, and role
- `POST /signup` — Register new user (Student, Teacher, Company)

### Projects
- `GET /projects` — List all projects (supports pagination)
- `GET /projects/{id}` — Get project details
- `POST /projects` — Create new project
- `PUT /projects/{id}` — Update project
- `DELETE /projects/{id}` — Delete project

### Applications
- `GET /applications?projectId={id}` — List applicants for a project
- `POST /applications` — Apply to a project
- `PUT /applications/{id}` — Update application status

### Reviews
- `GET /reviews?projectId={id}` — List reviews for a project
- `POST /reviews` — Add review to project/user

### Chat
- `GET /chat?roomId={id}` — Get chat messages
- `POST /chat` — Send message

### User Profile
- `GET /users/{id}` — Get user profile
- `PUT /users/{id}` — Update user profile

### Wallet
- `GET /wallet/{userId}` — Get wallet info
- `POST /wallet/withdraw` — Withdraw funds

## Data Models

### Project
```
{
  "id": "string",
  "title": "string",
  "company": "string",
  "pay": "string",
  "status": "open|applied|inProgress|completed",
  "deadline": "ISO8601 string",
  "reviews": [Review]
}
```

### Review
```
{
  "user": "string",
  "comment": "string",
  "rating": 1-5
}
```

### Application
```
{
  "id": "string",
  "projectId": "string",
  "userId": "string",
  "status": "pending|accepted|rejected"
}
```

### ChatMessage
```
{
  "id": "string",
  "roomId": "string",
  "sender": "string",
  "message": "string",
  "timestamp": "ISO8601 string"
}
```

### User
```
{
  "id": "string",
  "name": "string",
  "email": "string",
  "role": "Student|Teacher|Company",
  "isVerified": true|false,
  "examScore": int
}
```

### Wallet
```
{
  "userId": "string",
  "balance": "string",
  "transactions": [Transaction]
}
```

### Transaction
```
{
  "id": "string",
  "amount": "string",
  "type": "deposit|withdrawal",
  "timestamp": "ISO8601 string"
}
```
