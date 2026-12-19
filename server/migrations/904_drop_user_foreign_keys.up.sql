-- MUL-11571: retire the legacy foreign keys from cold tables to "user"
-- (MUL-11569). Nothing deletes a user row: account deletion anonymizes the
-- user and removes the account's own rows explicitly (account_deletion.sql), so
-- none of these delete actions fires, and with no delete there is no race for
-- the keys' row locks to close. The application already owns both jobs.
--
-- DROP CONSTRAINT is catalog-only, but it takes ACCESS EXCLUSIVE on both the
-- referencing table and "user", which is hot. Only cold tables are dropped
-- here; the keys from agent and agent_runtime, which are hot too, get their own
-- transactions in 905 and 906. Fail fast and retry on the next run rather than
-- queueing traffic behind a pending lock, the same as 825 and 873.
-- server/cmd/migrate/README.md describes running this by hand at a quiet time.
SET LOCAL lock_timeout = '2s';
SET LOCAL statement_timeout = '10s';

ALTER TABLE chat_session DROP CONSTRAINT IF EXISTS chat_session_creator_id_fkey;
ALTER TABLE feedback DROP CONSTRAINT IF EXISTS feedback_user_id_fkey;
ALTER TABLE github_installation DROP CONSTRAINT IF EXISTS github_installation_connected_by_id_fkey;
ALTER TABLE lark_installation DROP CONSTRAINT IF EXISTS lark_installation_installer_user_id_fkey;
ALTER TABLE member DROP CONSTRAINT IF EXISTS member_user_id_fkey;
ALTER TABLE notification_preference DROP CONSTRAINT IF EXISTS notification_preference_user_id_fkey;
ALTER TABLE personal_access_token DROP CONSTRAINT IF EXISTS personal_access_token_user_id_fkey;
ALTER TABLE pinned_item DROP CONSTRAINT IF EXISTS pinned_item_user_id_fkey;
ALTER TABLE skill DROP CONSTRAINT IF EXISTS skill_created_by_fkey;
ALTER TABLE task_token DROP CONSTRAINT IF EXISTS task_token_user_id_fkey;
ALTER TABLE workspace_invitation DROP CONSTRAINT IF EXISTS workspace_invitation_invitee_user_id_fkey;
ALTER TABLE workspace_invitation DROP CONSTRAINT IF EXISTS workspace_invitation_inviter_id_fkey;
