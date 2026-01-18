-- Create tickets table
CREATE TABLE IF NOT EXISTS tickets (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    email TEXT NOT NULL,
    name TEXT NOT NULL,
    course TEXT NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    reject_reason TEXT
);

-- Set permissions
-- Note: Supabase projects usually have RLS enabled by default or suggested.
-- But we will follow the provided SQL to grant permissions to anon and authenticated roles.
-- However, we should also enable RLS and add policies for better security if possible,
-- but the prompt implies following the architecture document.
-- The architecture document says:
-- GRANT SELECT ON tickets TO anon;
-- GRANT INSERT ON tickets TO anon;
-- GRANT ALL PRIVILEGES ON tickets TO authenticated;

GRANT SELECT ON tickets TO anon;
GRANT INSERT ON tickets TO anon;
GRANT ALL PRIVILEGES ON tickets TO authenticated;
GRANT ALL PRIVILEGES ON tickets TO service_role;

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_tickets_created_at ON tickets(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_tickets_status ON tickets(status);
CREATE INDEX IF NOT EXISTS idx_tickets_email ON tickets(email);
