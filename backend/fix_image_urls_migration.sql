-- Database Migration to Fix Image URL Issues
-- This script addresses the image loading 404 errors by:
-- 1. Converting unsplash.com URLs to local uploaded images
-- 2. Ensuring all image paths are relative (starting with /uploads/)
-- 3. Removing any localhost:5173 references
-- 4. Normalizing all image URL formats

USE boganto_blog;

-- Update blogs table: Convert unsplash URLs to local images and normalize paths
UPDATE blogs 
SET featured_image = '/uploads/1758801057_book-419589_640.jpg'
WHERE featured_image LIKE '%unsplash.com%' 
   OR featured_image LIKE '%localhost:5173%'
   OR featured_image LIKE '%photo-1481627834876-b7833e8f5570%';

UPDATE blogs 
SET featured_image = '/uploads/1758873063_a-book-1760998_1280.jpg'
WHERE featured_image LIKE '%photo-1524995997946-a1c2e315a42f%'
   OR featured_image LIKE '%photo-1516979187457-637abb4f9353%';

UPDATE blogs 
SET featured_image = '/uploads/1758779936_a-book-1760998_1280.jpg'
WHERE featured_image LIKE '%photo-1507003211169-0a1dd7228f2d%';

UPDATE blogs 
SET featured_image = '/uploads/1758801057_a-book-759873_640.jpg'
WHERE featured_image LIKE '%photo-1519904981063-b0cf448d479e%';

-- Normalize any paths that don't start with /uploads/ but contain upload filenames
UPDATE blogs 
SET featured_image = CONCAT('/uploads/', 
    SUBSTRING_INDEX(featured_image, '/', -1))
WHERE featured_image LIKE '%1758%' 
  AND featured_image NOT LIKE '/uploads/%';

-- Remove any localhost:5173 or localhost:8000 prefixes from image paths
UPDATE blogs 
SET featured_image = REGEXP_REPLACE(featured_image, '^https?://localhost:[0-9]+', '')
WHERE featured_image LIKE '%localhost:%';

-- Ensure all image paths start with /uploads/ if they contain a filename
UPDATE blogs 
SET featured_image = CONCAT('/uploads/', featured_image)
WHERE featured_image REGEXP '^[0-9]+_.*\\.(jpg|jpeg|png|webp|gif)$';

-- Update banner_images table: Convert unsplash URLs to local images
UPDATE banner_images 
SET image_url = '/uploads/1758801057_book-419589_640.jpg'
WHERE image_url LIKE '%unsplash.com%' 
   OR image_url LIKE '%localhost:5173%'
   OR image_url LIKE '%photo-1481627834876-b7833e8f5570%';

UPDATE banner_images 
SET image_url = '/uploads/1758873063_a-book-1760998_1280.jpg'
WHERE image_url LIKE '%photo-1524995997946-a1c2e315a42f%'
   OR image_url LIKE '%photo-1516979187457-637abb4f9353%';

UPDATE banner_images 
SET image_url = '/uploads/1758779936_a-book-1760998_1280.jpg'
WHERE image_url LIKE '%photo-1507003211169-0a1dd7228f2d%';

UPDATE banner_images 
SET image_url = '/uploads/1758801057_a-book-759873_640.jpg'
WHERE image_url LIKE '%photo-1519904981063-b0cf448d479e%';

-- Normalize banner image paths
UPDATE banner_images 
SET image_url = CONCAT('/uploads/', 
    SUBSTRING_INDEX(image_url, '/', -1))
WHERE image_url LIKE '%1758%' 
  AND image_url NOT LIKE '/uploads/%';

-- Remove localhost prefixes from banner images
UPDATE banner_images 
SET image_url = REGEXP_REPLACE(image_url, '^https?://localhost:[0-9]+', '')
WHERE image_url LIKE '%localhost:%';

-- Ensure banner image paths start with /uploads/ if they contain a filename
UPDATE banner_images 
SET image_url = CONCAT('/uploads/', image_url)
WHERE image_url REGEXP '^[0-9]+_.*\\.(jpg|jpeg|png|webp|gif)$';

-- Update related_books table: Fix image URLs if they exist
UPDATE related_books 
SET image_url = '/uploads/1758801057_book-419589_640.jpg'
WHERE image_url LIKE '%unsplash.com%' 
   OR image_url LIKE '%localhost:5173%';

-- Normalize related books image paths
UPDATE related_books 
SET image_url = CONCAT('/uploads/', 
    SUBSTRING_INDEX(image_url, '/', -1))
WHERE image_url LIKE '%1758%' 
  AND image_url NOT LIKE '/uploads/%'
  AND image_url IS NOT NULL;

-- Remove localhost prefixes from related books
UPDATE related_books 
SET image_url = REGEXP_REPLACE(image_url, '^https?://localhost:[0-9]+', '')
WHERE image_url LIKE '%localhost:%';

-- Ensure related books image paths start with /uploads/ if they contain a filename
UPDATE related_books 
SET image_url = CONCAT('/uploads/', image_url)
WHERE image_url REGEXP '^[0-9]+_.*\\.(jpg|jpeg|png|webp|gif)$';

-- Clean up any featured_image_2 field if it exists (from dual image support)
-- Skip this section since featured_image_2 column doesn't exist in current schema

-- Verification queries (commented out for production)
-- SELECT 'Blogs with fixed images:' as info;
-- SELECT id, title, featured_image FROM blogs WHERE featured_image IS NOT NULL ORDER BY id;

-- SELECT 'Banner images fixed:' as info;
-- SELECT id, title, image_url FROM banner_images ORDER BY sort_order;

-- SELECT 'Related books with images:' as info; 
-- SELECT id, blog_id, title, image_url FROM related_books WHERE image_url IS NOT NULL;

-- Final cleanup: Set NULL for any remaining invalid URLs
UPDATE blogs SET featured_image = NULL 
WHERE featured_image = '' OR featured_image = 'null' OR featured_image = 'undefined';

UPDATE banner_images SET image_url = '/uploads/1758801057_book-419589_640.jpg'
WHERE image_url = '' OR image_url = 'null' OR image_url = 'undefined';

UPDATE related_books SET image_url = NULL
WHERE image_url = '' OR image_url = 'null' OR image_url = 'undefined';

-- Success message
SELECT 'Image URL migration completed successfully!' as result;