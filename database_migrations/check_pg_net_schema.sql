-- Check how pg_net is installed
SELECT extname, extnamespace::regnamespace AS schema
FROM pg_extension 
WHERE extname = 'pg_net';

-- Check available pg_net functions
SELECT 
    n.nspname as schema,
    p.proname as function_name,
    pg_get_function_arguments(p.oid) as arguments
FROM pg_proc p
JOIN pg_namespace n ON p.pronamespace = n.oid
WHERE p.proname LIKE '%http%'
  AND n.nspname IN ('extensions', 'pg_net', 'public');
