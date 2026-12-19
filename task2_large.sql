-- ============================================================
-- DATA3404 Assignment 2 - Task 2 (large dataset)
-- Authors: Arnav Chaddha, Vedang Goyal, Arya Chowdhary
-- Top-10 Australian neighbourhoods: verified host, Wifi,
--   >= 650 positive reviews ("great place" / "clean place").
-- Chosen index: trigram GIN on LOWER(comments).


-- Note: plain B-tree indexes were tested and gave no benefit
--   (the planner ignores them for the LIKE filter), so they are
--   intentionally NOT created here.
-- ============================================================
SET search_path = airbnb, public;

--import trigram
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- Drop any prior version of the index for a clean run
DROP INDEX IF EXISTS idx_reviews_large_comments_trgm;

-- Create the chosen index
CREATE INDEX idx_reviews_large_comments_trgm
    ON reviews_large USING gin (LOWER(comments) gin_trgm_ops);
ANALYZE reviews_large;

-- Query
WITH positive_reviews AS (
    SELECT
        listing_id,
        COUNT(*) AS num_positive_reviews,
        MAX(review_date) AS most_recent_review
    FROM reviews_large
    WHERE LOWER(comments) LIKE '%great place%'
       OR LOWER(comments) LIKE '%clean place%'
    GROUP BY listing_id
)
SELECT
    c.city_name,
    n.nhood_name,
    COUNT(DISTINCT l.id) AS num_listings,
    SUM(pr.num_positive_reviews) AS num_positive_reviews,
    AVG(l.rating) AS avg_rating,
    MAX(pr.most_recent_review) AS most_recent_review
FROM listings_large l
JOIN hosts h
    ON l.host_id = h.id
JOIN cities c
    ON l.city_id = c.id
JOIN neighbourhoods n
    ON l.neighbourhood = n.id
JOIN positive_reviews pr
    ON l.id = pr.listing_id
WHERE c.country = 'Australia'
  AND h.is_verified = 't'
  AND 'Wifi' = ANY(l.amenities)
GROUP BY c.city_name, n.nhood_name
HAVING SUM(pr.num_positive_reviews) >= 650
ORDER BY num_listings DESC, num_positive_reviews DESC
LIMIT 10;

-- Optional cleanup (uncomment to drop the index after evaluation)
-- DROP INDEX IF EXISTS idx_reviews_large_comments_trgm;
