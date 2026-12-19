-- Deliberately do not restore the foreign keys 906 dropped, as in 118, 173, 193
-- and 873: the application owns these relationships in both migration
-- directions, and re-adding them would validate both tables under lock on
-- rollback.
SELECT 1;
