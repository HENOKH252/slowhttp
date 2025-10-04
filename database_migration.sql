-- Database Migration Script for SlowHTTP C2 System
-- Version: 1.0
-- Date: 2025-10-04

-- Add missing columns to attack_results table
ALTER TABLE attack_results ADD COLUMN IF NOT EXISTS bytes_sent INTEGER DEFAULT 0;
ALTER TABLE attack_results ADD COLUMN IF NOT EXISTS cpu_usage REAL;
ALTER TABLE attack_results ADD COLUMN IF NOT EXISTS memory_usage REAL;
ALTER TABLE attack_results ADD COLUMN IF NOT EXISTS response_codes TEXT;

-- Add missing columns to vps_nodes table
ALTER TABLE vps_nodes ADD COLUMN IF NOT EXISTS last_seen TIMESTAMP;
ALTER TABLE vps_nodes ADD COLUMN IF NOT EXISTS location TEXT;
ALTER TABLE vps_nodes ADD COLUMN IF NOT EXISTS tags TEXT;
ALTER TABLE vps_nodes ADD COLUMN IF NOT EXISTS system_info TEXT;

-- Add missing columns to attack_sessions table
ALTER TABLE attack_sessions ADD COLUMN IF NOT EXISTS target_host TEXT;
ALTER TABLE attack_sessions ADD COLUMN IF NOT EXISTS notes TEXT;
ALTER TABLE attack_sessions ADD COLUMN IF NOT EXISTS target_info TEXT;

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_attack_results_session_id ON attack_results(session_id);
CREATE INDEX IF NOT EXISTS idx_attack_results_timestamp ON attack_results(timestamp);
CREATE INDEX IF NOT EXISTS idx_attack_sessions_status ON attack_sessions(status);
CREATE INDEX IF NOT EXISTS idx_vps_nodes_status ON vps_nodes(status);
CREATE INDEX IF NOT EXISTS idx_vps_nodes_ip ON vps_nodes(ip_address);

-- Create migration log table
CREATE TABLE IF NOT EXISTS migration_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    version TEXT NOT NULL,
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    description TEXT
);

-- Log this migration
INSERT INTO migration_log (version, description) 
VALUES ('1.0', 'Added missing columns and indexes');