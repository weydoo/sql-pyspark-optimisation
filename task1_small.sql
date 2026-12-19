-- ============================================================
-- DATA3404 Assignment 2 - Task 1 (small dataset)
-- Authors: Arnav Chaddha, Vedang Goyal, Arya Chowdhary
-- Top-10 Melbourne superhost listings by 2025 review count.
-- Chosen index: composite B-tree (listing_id, review_date) on reviews.
--   - listing_id leads to drive the join probe per qualifying listing
--   - review_date trailing lets the 2025 range + MAX() be served from
--     the index (Index Only Scan), avoiding heap visits.
-- ============================================================
SET search_path = airbnb, public;

-- Drop any prior version of the index for a clean run
DROP INDEX IF EXISTS idx_reviews_small_listing_date;

-- Create composite index for range scan predicate
CREATE INDEX idx_reviews_small_listing_date
    ON reviews_small (listing_id, review_date);
ANALYZE reviews_small;

-- Query
SELECT
    l.id,
    l.listing_name,
    COUNT(*) AS num_reviews,
    MAX(r.review_date) AS last_review_date
FROM listings_small l
JOIN hosts_small h
    ON l.host_id = h.id
JOIN cities c
    ON l.city_id = c.id
JOIN reviews_small r
    ON l.id = r.listing_id
WHERE c.city_name = 'Melbourne'
    AND h.is_superhost = 't'
    AND r.review_date >= DATE '2025-01-01'
    AND r.review_date <  DATE '2026-01-01'
GROUP BY
    l.id,
    l.listing_name
ORDER BY
    num_reviews DESC,
    last_review_date DESC
LIMIT 10;


