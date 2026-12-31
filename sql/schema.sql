

create table products(
	id BIGint generated always as identity primary key,
	source varchar(50) not null,
	external_sku varchar(100) ,
	name text not null,
	url text not null unique ,
	target_price numeric(14,2) not null check (target_price > 0),
	currency varchar(3) not null default 'VND',
	is_active boolean not null default true,
	last_notified_price numeric(14,2) check(last_notified_price is null or last_notified_price > 0),
	last_notified_at TIMESTAMPTZ,
	created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE price_history (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    product_id BIGINT NOT NULL,

    price NUMERIC(14, 2) NOT NULL
        CHECK (price > 0),

    original_price NUMERIC(14, 2)
        CHECK (
            original_price IS NULL
            OR original_price > 0
        ),

    currency VARCHAR(3) NOT NULL DEFAULT 'VND',

    availability VARCHAR(30) NOT NULL DEFAULT 'in_stock'
        CHECK (
            availability IN (
                'in_stock',
                'out_of_stock',
                'unknown'
            )
        ),

    scraped_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_price_history_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE
);


-- =============================================
-- 4. CREATE INDEXES
-- =============================================

CREATE INDEX  IF NOT EXISTS idx_price_history_product_time 
ON price_history (product_id, scraped_at DESC);

-- Tăng tốc lấy các sản phẩm đang được theo dõi
CREATE INDEX idx_products_active
    ON products(is_active)
    WHERE is_active = TRUE;