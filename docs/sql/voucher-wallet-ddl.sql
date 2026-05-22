-- Voucher, wallet, and audit tables
CREATE TABLE vouchers (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    purchaser_uid VARCHAR(191) NOT NULL,
    recipient_type VARCHAR(16) NOT NULL,
    recipient_email VARCHAR(191) NULL,
    recipient_phone VARCHAR(32) NULL,
    message_template_key VARCHAR(64) NULL,
    message_custom VARCHAR(500) NULL,
    amount_cents BIGINT NOT NULL,
    currency VARCHAR(8) NOT NULL,
    status VARCHAR(32) NOT NULL,
    delivery_status VARCHAR(32) NOT NULL,
    stripe_payment_intent_id VARCHAR(191) UNIQUE NULL,
    voucher_code_hash VARBINARY(32) NOT NULL UNIQUE,
    voucher_code_last4 VARCHAR(8) NOT NULL,
    redeemed_by_uid VARCHAR(191) NULL,
    redeemed_at DATETIME(6) NULL,
    expires_at DATETIME(6) NULL,
    created_at DATETIME(6) NOT NULL,
    updated_at DATETIME(6) NOT NULL,
    version BIGINT,
    INDEX idx_voucher_purchaser (purchaser_uid),
    INDEX idx_voucher_status (status),
    INDEX idx_voucher_redeemed (redeemed_by_uid),
    INDEX idx_voucher_expires (expires_at)
) ENGINE=InnoDB;

CREATE TABLE wallets (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    uid VARCHAR(191) UNIQUE NOT NULL,
    currency VARCHAR(8) NOT NULL,
    balance_cents BIGINT NOT NULL,
    created_at DATETIME(6) NOT NULL,
    updated_at DATETIME(6) NOT NULL,
    version BIGINT
) ENGINE=InnoDB;

CREATE TABLE wallet_transactions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    uid VARCHAR(191) NOT NULL,
    type VARCHAR(32) NOT NULL,
    amount_cents BIGINT NOT NULL,
    currency VARCHAR(8) NOT NULL,
    reference_type VARCHAR(32) NULL,
    reference_id BIGINT NULL,
    note VARCHAR(255) NULL,
    created_at DATETIME(6) NOT NULL,
    INDEX idx_wallet_tx_uid (uid),
    INDEX idx_wallet_tx_created (created_at),
    INDEX idx_wallet_tx_reference (reference_type, reference_id)
) ENGINE=InnoDB;

CREATE TABLE audit_log (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    actor_uid VARCHAR(191) NULL,
    actor_role VARCHAR(32) NOT NULL,
    action VARCHAR(64) NOT NULL,
    entity_type VARCHAR(64) NULL,
    entity_id VARCHAR(64) NULL,
    success BOOLEAN NOT NULL,
    failure_reason VARCHAR(255) NULL,
    request_id VARCHAR(64) NULL,
    correlation_id VARCHAR(64) NULL,
    ip VARCHAR(64) NULL,
    user_agent VARCHAR(255) NULL,
    before_json JSON NULL,
    after_json JSON NULL,
    created_at DATETIME(6) NOT NULL,
    INDEX idx_audit_actor (actor_uid),
    INDEX idx_audit_action (action),
    INDEX idx_audit_entity (entity_type, entity_id),
    INDEX idx_audit_created (created_at)
) ENGINE=InnoDB;
