
-- Initial database schema for EstateFlow CRM
-- Flyway version 2.1: runs after V2 and before V3/V4.

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(255) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT users_role_check
        CHECK (role IN ('SUPER_ADMIN', 'OWNER', 'AGENT', 'CUSTOMER'))
);

CREATE TABLE IF NOT EXISTS agent_profiles (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    user_id UUID NOT NULL UNIQUE REFERENCES users(id),
    display_name VARCHAR(255) NOT NULL,
    bio VARCHAR(2000),
    phone VARCHAR(255) NOT NULL,
    experience_years INTEGER NOT NULL,
    specialization VARCHAR(255) NOT NULL,
    profile_image_url VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS customer_profiles (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    user_id UUID NOT NULL UNIQUE REFERENCES users(id),
    display_name VARCHAR(255) NOT NULL,
    phone VARCHAR(255) NOT NULL,
    preferred_location VARCHAR(255),
    budget_max NUMERIC(14,2),
    requirements VARCHAR(2000)
);

CREATE TABLE IF NOT EXISTS properties (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    title VARCHAR(255) NOT NULL,
    type VARCHAR(255) NOT NULL,
    status VARCHAR(255) NOT NULL DEFAULT 'AVAILABLE',
    price NUMERIC(14,2) NOT NULL,
    base_price NUMERIC(14,2),
    area_sqft INTEGER NOT NULL,
    location VARCHAR(255),
    configuration VARCHAR(255),
    image_url TEXT,
    CONSTRAINT properties_status_check
        CHECK (status IN ('AVAILABLE', 'RESERVED', 'SOLD', 'ARCHIVED'))
);

CREATE TABLE IF NOT EXISTS leads (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(255) NOT NULL,
    stage VARCHAR(255) NOT NULL,
    budget_max NUMERIC(14,2),
    agent_id UUID NOT NULL REFERENCES users(id),
    customer_id UUID REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS site_visits (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    lead_id UUID NOT NULL REFERENCES leads(id),
    property_id UUID NOT NULL REFERENCES properties(id),
    agent_id UUID NOT NULL REFERENCES users(id),
    visit_time TIMESTAMPTZ NOT NULL,
    status VARCHAR(255) NOT NULL,
    feedback VARCHAR(2000)
);

CREATE TABLE IF NOT EXISTS deals (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    lead_id UUID NOT NULL REFERENCES leads(id),
    property_id UUID NOT NULL UNIQUE REFERENCES properties(id),
    final_price NUMERIC(14,2) NOT NULL,
    closed_date DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS agent_assignment_requests (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    customer_id UUID NOT NULL REFERENCES users(id),
    agent_id UUID NOT NULL REFERENCES users(id),
    property_id UUID REFERENCES properties(id),
    lead_id UUID REFERENCES leads(id),
    status VARCHAR(255) NOT NULL,
    requirements VARCHAR(2000),
    version BIGINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS property_recommendations (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    agent_id UUID NOT NULL REFERENCES users(id),
    customer_id UUID NOT NULL REFERENCES users(id),
    property_id UUID NOT NULL REFERENCES properties(id),
    note VARCHAR(1000),
    CONSTRAINT uk_property_recommendation
        UNIQUE (agent_id, customer_id, property_id)
);

CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    recipient_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    message VARCHAR(2000) NOT NULL,
    notification_type VARCHAR(255) NOT NULL,
    related_entity_id UUID,
    is_read BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE INDEX IF NOT EXISTS idx_properties_status ON properties(status);
CREATE INDEX IF NOT EXISTS idx_properties_type ON properties(type);
CREATE INDEX IF NOT EXISTS idx_assignment_agent_status
    ON agent_assignment_requests(agent_id, status);
CREATE INDEX IF NOT EXISTS idx_assignment_customer_status
    ON agent_assignment_requests(customer_id, status);
CREATE INDEX IF NOT EXISTS idx_notifications_recipient_read
    ON notifications(recipient_id, is_read);
