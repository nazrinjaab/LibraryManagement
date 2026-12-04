# 📚 Library Management API

A RESTful API for managing a library: books, members, and book loans with real business rules.
Built with **Spring Boot**, **PostgreSQL**, **Liquibase** and **Docker**.

---

## ✨ Features

- Full **CRUD** for books and members
- **Borrow** and **return** books with business rules enforced
- Concurrency-safe stock management (no negative stock, no double returns)
- Centralized **exception handling** with clear HTTP status codes
- **Validation** of all incoming data
- **i18n**: error messages in English, Azerbaijani and Russian
- **Swagger UI** documentation and a ready-to-use **Postman collection**
- **Unit tests** for all loan business rules
- Fully **dockerized**: one command starts the app and the database

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| Language | Java 17 |
| Framework | Spring Boot 4 (Web, Data JPA, Validation) |
| Database | PostgreSQL 16 |
| Migrations | Liquibase |
| Documentation | SpringDoc OpenAPI (Swagger UI) |
| Testing | JUnit 5, Mockito, AssertJ |
| Build | Gradle |
| Containerization | Docker, Docker Compose |

---

## 📐 Business Rules

| # | Rule | Response |
|---|---|---|
| 1 | A book cannot be borrowed if no copies are available | `409 Conflict` |
| 2 | A member can have at most **3 active loans** | `409 Conflict` |
| 3 | Stock decreases on borrow and increases on return, atomically; it never goes negative | — |
| 4 | Only an `ACTIVE` loan can be returned; returning twice is rejected | `409 Conflict` |

Additional rules:
- ISBN and member email must be unique → `409`
- A book's total copies cannot be set below the number currently borrowed → `409`
- Books and members with loan history cannot be deleted (history is preserved) → `409`

### Concurrency
- **Borrow**: stock is decreased with a single atomic SQL update
  (`UPDATE ... WHERE available_copies > 0`), so two simultaneous requests can never take the last copy twice.
- **Return** and **book update**: the row is locked with a pessimistic lock (`SELECT ... FOR UPDATE`).
- A database `CHECK` constraint guarantees `0 <= available_copies <= total_copies` as a last line of defense.

---

## 🏗 Architecture

```
controller  →  service  →  repository  →  PostgreSQL
    ↑            ↑
   dto       exception (GlobalExceptionHandler + i18n)
```

```
src/main/java/org/example/librarymanagement
├── controller   # REST endpoints
├── service      # Business logic and rules
├── repository   # Spring Data JPA repositories
├── entity       # JPA entities: Book, Member, Loan
├── enums        # LoanStatus
├── dto          # Request / response objects
└── exception    # Custom exceptions and global handler
```

**Data model:** `Loan` links a `Book` and a `Member` (`@ManyToOne` on both sides).

---

## 🚀 Getting Started

### Option 1: Docker (recommended)

Requires only **Docker Desktop**.

```bash
git clone https://github.com/nazrinjaab/LibraryManagement.git
cd LibraryManagement
docker compose up -d --build
```

Open Swagger UI: **http://localhost:8080/swagger-ui.html**

Stop everything:
```bash
docker compose down
```

### Option 2: Run locally (for development)

```bash
docker compose up -d postgres     # start only the database
./gradlew bootRun                 # start the application
```

### Run the tests

```bash
./gradlew test
```

---

## 📡 API Endpoints

Base URL: `http://localhost:8080/api/v1`

### Books
| Method | Endpoint | Description | Success |
|---|---|---|---|
| GET | `/books` | List all books | 200 |
| GET | `/books/{id}` | Get a book | 200 |
| POST | `/books` | Create a book | 201 |
| PUT | `/books/{id}` | Update a book | 200 |
| DELETE | `/books/{id}` | Delete a book | 204 |

### Members
| Method | Endpoint | Description | Success |
|---|---|---|---|
| GET | `/members` | List all members | 200 |
| GET | `/members/{id}` | Get a member | 200 |
| POST | `/members` | Create a member | 201 |
| PUT | `/members/{id}` | Update a member | 200 |
| DELETE | `/members/{id}` | Delete a member | 204 |

### Loans
| Method | Endpoint | Description | Success |
|---|---|---|---|
| GET | `/loans` | List all loans | 200 |
| GET | `/loans/{id}` | Get a loan | 200 |
| POST | `/loans` | Borrow a book | 201 |
| POST | `/loans/{id}/return` | Return a book | 200 |

Loans have no generic `PUT`/`DELETE` on purpose: a loan is a transaction record and changes only through business operations, so stock and history stay consistent.

### Example: borrow a book

```http
POST /api/v1/loans
Content-Type: application/json

{ "bookId": 1, "memberId": 1 }
```

```json
{
  "id": 1,
  "bookId": 1,
  "bookTitle": "Əli və Nino",
  "memberId": 1,
  "memberFullName": "Nazrin Abbasova",
  "loanDate": "2026-12-06",
  "returnDate": null,
  "status": "ACTIVE"
}
```

---

## ⚠️ Error Handling

All errors share one format:

```json
{
  "status": 400,
  "message": "Validation failed",
  "errors": { "title": "must not be blank" },
  "timestamp": "2026-12-06T12:00:00"
}
```

| Status | When |
|---|---|
| 400 Bad Request | Invalid input (validation) |
| 404 Not Found | Book, member or loan does not exist |
| 409 Conflict | A business rule is violated |

---

## 🌍 Internationalization (i18n)

Send the `Accept-Language` header to choose the language of error messages:

| Header | Message |
|---|---|
| `en` (default) | Book not found: 999 |
| `az` | Kitab tapılmadı: 999 |
| `ru` | Книга не найдена: 999 |

Messages live in `src/main/resources/messages*.properties`. A new language only needs a new file.

---

## 🧪 Postman

Import `postman/LibraryManagement.postman_collection.json` into Postman.
It contains all endpoints with sample data and an **i18n Demo** folder.

---

## 🔮 Future Improvements

- Authentication and role-based access with Spring Security (librarian vs member)
- Soft delete for books and members
- Due dates and overdue fines
- Search and pagination

---

## 👩‍💻 Author

**Nazrin Abbasova**: [GitHub](https://github.com/nazrinjaab)
