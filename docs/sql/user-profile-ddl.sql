-- User profile data used for billing contact information
CREATE TABLE user_profiles (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    firebase_uid VARCHAR(191) NOT NULL UNIQUE,
    email VARCHAR(191) NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    phone_number VARCHAR(32) NOT NULL,
    company_name VARCHAR(191) NULL,
    vat_id VARCHAR(64) NULL,
    street VARCHAR(191) NOT NULL,
    house_number VARCHAR(32) NULL,
    address_line2 VARCHAR(191) NULL,
    postal_code VARCHAR(32) NOT NULL,
    city VARCHAR(191) NOT NULL,
    country_code CHAR(2) NOT NULL,
    created_at DATETIME(6) NOT NULL,
    updated_at DATETIME(6) NOT NULL,
    version BIGINT,
    UNIQUE KEY idx_user_profiles_firebase_uid (firebase_uid),
    KEY idx_user_profiles_email (email)
);

-- GDPR-style pending deletion tracking (stores snapshot until purge)
CREATE TABLE user_deletion_requests (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    firebase_uid VARCHAR(191) NOT NULL UNIQUE,
    requested_at DATETIME(6) NOT NULL,
    purge_after DATETIME(6) NOT NULL,
    status VARCHAR(32) NOT NULL,
    snapshot_json JSON NOT NULL,
    created_at DATETIME(6) NOT NULL,
    updated_at DATETIME(6) NOT NULL,
    version BIGINT,
    UNIQUE KEY idx_user_deletion_requests_uid (firebase_uid),
    KEY idx_user_deletion_requests_purge_after (purge_after),
    KEY idx_user_deletion_requests_status (status)
);
