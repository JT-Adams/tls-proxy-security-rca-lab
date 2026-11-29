-- Support Triage Schema, Seed Data & Investigation Queries
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    account_status VARCHAR(20) NOT NULL,
    failed_logins INT DEFAULT 0
);

CREATE TABLE api_audit_logs (
    log_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id),
    endpoint VARCHAR(100) NOT NULL,
    http_status INT NOT NULL,
    logged_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO users (user_id, username, email, account_status, failed_logins) VALUES
(101, 'admin', 'admin@api-server.local', 'active', 0),
(102, 'bob_builder', 'bob@the_builder.io', 'locked', 6),
(103, 'carol_opsec', 'carol@cloudnest.net', 'active', 1);

INSERT INTO api_audit_logs (user_id, endpoint, http_status) VALUES
(101, '/api/v1/auth/login', 200),
(102, '/api/v1/auth/login', 401),
(102, '/api/v1/auth/login', 429),
(103, '/api/v1/analytics', 504);

-- Isolate locked accounts and HTTP 4xx/5xx API failures
SELECT u.user_id, u.username, u.email, u.account_status, u.failed_logins,
       a.endpoint, a.http_status, a.logged_at
FROM users u
JOIN api_audit_logs a ON u.user_id = a.user_id
WHERE u.account_status = 'locked' OR a.http_status >= 400;
