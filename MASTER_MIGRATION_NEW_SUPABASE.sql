-- ==============================================================================
-- TRENDY GLITTERZ: COMPLETE ALL-IN-ONE DATABASE MIGRATION & SEED
-- Project: juvmlpfmcwfsfkxajbvr
-- Run this in: Supabase Dashboard -> SQL Editor -> New Query -> Run
-- ==============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. PRODUCTS TABLE
CREATE TABLE IF NOT EXISTS public.product

s (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name        TEXT NOT NULL,
  price       NUMERIC(10,2) NOT NULL,
  old_price   NUMERIC(10,2),
  category    TEXT NOT NULL,
  image       TEXT,
  images      TEXT[],
  description TEXT,
  stock       INTEGER DEFAULT 0,
  featured    BOOLEAN DEFAULT FALSE,
  is_imported BOOLEAN DEFAULT FALSE,
  is_sold_out BOOLEAN DEFAULT FALSE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable RLS on products
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can view products" ON public.products;
CREATE POLICY "Anyone can view products"
  ON public.products FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Service role manages products" ON public.products;
CREATE POLICY "Service role manages products"
  ON public.products FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

-- 3. ORDERS TABLE
CREATE TABLE IF NOT EXISTS public.orders (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id             UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  customer_name       TEXT NOT NULL,
  customer_email      TEXT NOT NULL,
  customer_phone      TEXT,
  address             TEXT NOT NULL,
  city                TEXT,
  state               TEXT,
  pincode             TEXT,
  total               NUMERIC(10,2) NOT NULL,
  status              TEXT NOT NULL DEFAULT 'pending'
                        CHECK (status IN ('pending', 'processing', 'shipped', 'delivered', 'cancelled')),
  notes               TEXT,
  razorpay_payment_id TEXT,
  razorpay_order_id   TEXT,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Service role manages orders" ON public.orders;
CREATE POLICY "Service role manages orders"
  ON public.orders FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Users can view own orders" ON public.orders;
CREATE POLICY "Users can view own orders"
  ON public.orders FOR SELECT
  USING (auth.uid() = user_id);

-- 4. ORDER ITEMS TABLE
CREATE TABLE IF NOT EXISTS public.order_items (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id      UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  product_id    UUID REFERENCES public.products(id) ON DELETE SET NULL,
  product_name  TEXT NOT NULL,
  product_image TEXT,
  price         NUMERIC(10,2) NOT NULL,
  quantity      INTEGER NOT NULL DEFAULT 1,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Service role manages order items" ON public.order_items;
CREATE POLICY "Service role manages order items"
  ON public.order_items FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

-- 5. WISHLIST TABLE
CREATE TABLE IF NOT EXISTS public.wishlist (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    TEXT NOT NULL,
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, product_id)
);

ALTER TABLE public.wishlist ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Service role manages wishlist" ON public.wishlist;
CREATE POLICY "Service role manages wishlist"
  ON public.wishlist FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Users manage their wishlist" ON public.wishlist;
CREATE POLICY "Users manage their wishlist"
  ON public.wishlist FOR ALL
  USING (true)
  WITH CHECK (true);

-- 6. PRODUCT REVIEWS TABLE
CREATE TABLE IF NOT EXISTS public.product_reviews (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id  UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  clerk_id    TEXT NOT NULL,
  user_name   TEXT NOT NULL,
  user_email  TEXT NOT NULL,
  rating      INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment     TEXT NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reviews_product_id ON public.product_reviews(product_id);
CREATE INDEX IF NOT EXISTS idx_reviews_clerk_id ON public.product_reviews(clerk_id);

ALTER TABLE public.product_reviews ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can read reviews" ON public.product_reviews;
CREATE POLICY "Anyone can read reviews"
  ON public.product_reviews FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Service role manages reviews" ON public.product_reviews;
CREATE POLICY "Service role manages reviews"
  ON public.product_reviews FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

-- 7. ORDERS SUMMARY VIEW
CREATE OR REPLACE VIEW public.orders_summary
WITH (security_invoker = on) AS
  SELECT
    o.*,
    COUNT(oi.id) AS item_count
  FROM public.orders o
  LEFT JOIN public.order_items oi ON oi.order_id = o.id
  GROUP BY o.id;

-- 8. SEED ALL PRODUCTS
INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('e0ab6418-18e9-409c-b087-ff7627593109', 'Xuping neck piece', 5500, NULL, 'Xuping Neckpiece', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778760134736-on6799ko6dc.jpg', NULL, 'demo product just', 50, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('91d70127-4045-47cf-9317-08f733cc08cd', 'ring demo 2', 1, NULL, 'Rings', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757935080-zlp1hrqmxo9.jpg', NULL, 'it was demo product just for testing', 30, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('1f54d949-efa5-4d7d-8e5e-87adf1814307', 'chains demo 2', 250, NULL, 'Chains', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757872994-okj9hujklyk.jpg', NULL, 'it was demo product just for testing', 0, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('2fc49af2-b77e-473d-b28b-83830fbe357f', 'bands demo 1', 700, NULL, 'Bands', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757816384-b9jqxeoxrdg.jpg', NULL, 'it was demo product just for testing', 100, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('8c3e41b9-50fd-4894-90bd-e624d71a32b3', 'Xuping finger ring 1', 550, NULL, 'Xuping Finger Rings', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757702651-9kvvhvjjm8.jpg', NULL, 'it was demo product just for testing', 200, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('34e847a5-f4d2-4cb2-9830-dbc2946b289d', 'Xuping bracelet 1', 700, NULL, 'Xuping Bracelets', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757402679-phpdkwulh3g.jpg', NULL, 'it was demo product just for testing', 500, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('5ffe3d82-171c-46eb-8f0a-086e43bcbf22', 'Xpuing neckpiece', 600, NULL, 'Earrings', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757287311-7yrhsk05umm.jpg', NULL, 'it was demo product just for testing', 50, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('90509204-c0f0-4f96-85a9-0f3146a04e0f', 'Xuping earing 1', 500, NULL, 'Xuping Earrings', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757135698-4ovlbjdwjre.jpg', NULL, 'it was demo product just for testing', 50, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('b8d6009e-8791-41b1-846b-3466a789649f', 'traditional earing 1', 600, NULL, 'Traditional Earrings', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757081867-qmagfrtpexg.jpg', NULL, 'it was demo product just for testing', 50, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('899819f3-6ad5-4a24-81b5-117bde9bc869', 'Korean earing', 400, NULL, 'Korean Earrings', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778757023764-sg7ojpf1fsp.jpg', NULL, 'it was demo product just for testing', 20, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('80217d82-e658-4460-8f92-c0e466353876', 'clips for hair (combo)', 350, NULL, 'Hair Accessories', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778756935692-2wd11op599r.jpg', NULL, 'it was demo product just for testing', 100, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('736c77c6-7b04-46c7-8451-c5a348d4fa61', 'Ring 1', 300, NULL, 'Finger Rings', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778756882512-zq1ato7qclh.jpg', NULL, 'it was demo product just for testing', 30, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('10aa29f0-0f41-4fdf-b59e-0483543dcfe0', 'bracelets', 350, NULL, 'Bracelets', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778756758619-l8wu1f2a55.jpg', NULL, 'it was demo product just for testing', 20, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('980dccd2-57ea-4f48-a7bc-2c97c1588c0b', 'chain 1', 300, NULL, 'Neckpiece', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778756732956-lgeimfhagxj.jpg', NULL, 'it was demo product just for testing', 20, TRUE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

INSERT INTO public.products (id, name, price, old_price, category, image, images, description, stock, featured, is_imported, is_sold_out)
VALUES ('a90201d8-4c43-4944-b564-7c164087e8b2', 'earing demo 1', 200, NULL, 'Earrings', 'https://zlouhiealaldfvqqjhop.supabase.co/storage/v1/object/public/product-images/product-1778756699725-pggsqdr8j1.jpeg', NULL, 'it was demo product just for testing', 10, FALSE, FALSE, FALSE)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  old_price = EXCLUDED.old_price,
  category = EXCLUDED.category,
  image = EXCLUDED.image,
  images = EXCLUDED.images,
  description = EXCLUDED.description,
  stock = EXCLUDED.stock,
  featured = EXCLUDED.featured,
  is_imported = EXCLUDED.is_imported,
  is_sold_out = EXCLUDED.is_sold_out;

-- 9. NOTIFY SCHEMA RELOAD
SELECT pg_notify('pgrst', 'reload schema');
