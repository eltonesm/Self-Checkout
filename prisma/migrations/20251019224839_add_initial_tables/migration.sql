BEGIN;

-- UUID e afins
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Enums
DO $$ BEGIN
  CREATE TYPE "OrderStatus" AS ENUM ('PENDING','IN_PREPARATION','FINISHED');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE "ConsumptionMethod" AS ENUM ('TAKEWAY','DINE_IN');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Trigger p/ updatedAt
CREATE OR REPLACE FUNCTION set_updated_at() RETURNS trigger AS $$
BEGIN
  NEW."updatedAt" = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Tabelas
CREATE TABLE IF NOT EXISTS "Restaurant" (
  "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  "name" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "description" TEXT NOT NULL,
  "avatarImageUrl" TEXT NOT NULL,
  "coverImageUrl" TEXT NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "MenuCategory" (
  "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  "name" TEXT NOT NULL,
  "restaurantId" UUID NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "MenuCategory_restaurantId_fkey"
    FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id")
    ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS "Product" (
  "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  "name" TEXT NOT NULL,
  "description" TEXT NOT NULL,
  "price" DOUBLE PRECISION NOT NULL,
  "imageUrl" TEXT NOT NULL,
  "ingredients" TEXT[] NOT NULL DEFAULT '{}',
  "restaurantId" UUID NOT NULL,
  "menuCategoryId" UUID NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "Product_restaurantId_fkey"
    FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id")
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "Product_menuCategoryId_fkey"
    FOREIGN KEY ("menuCategoryId") REFERENCES "MenuCategory"("id")
    ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS "Order" (
  "id" SERIAL PRIMARY KEY,
  "total" DOUBLE PRECISION NOT NULL,
  "status" "OrderStatus" NOT NULL,
  "consumptionMethod" "ConsumptionMethod" NOT NULL,
  "restaurantId" UUID NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "Order_restaurantId_fkey"
    FOREIGN KEY ("restaurantId") REFERENCES "Restaurant"("id")
    ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS "OrderProduct" (
  "id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  "productId" UUID NOT NULL,
  "orderId" INT NOT NULL,
  "quantity" INT NOT NULL,
  "price" DOUBLE PRECISION NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "OrderProduct_productId_fkey"
    FOREIGN KEY ("productId") REFERENCES "Product"("id")
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "OrderProduct_orderId_fkey"
    FOREIGN KEY ("orderId") REFERENCES "Order"("id")
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- Índices úteis
CREATE INDEX IF NOT EXISTS "MenuCategory_restaurantId_idx" ON "MenuCategory" ("restaurantId");
CREATE INDEX IF NOT EXISTS "Product_restaurantId_idx" ON "Product" ("restaurantId");
CREATE INDEX IF NOT EXISTS "Product_menuCategoryId_idx" ON "Product" ("menuCategoryId");
CREATE INDEX IF NOT EXISTS "Order_restaurantId_idx" ON "Order" ("restaurantId");
CREATE INDEX IF NOT EXISTS "OrderProduct_productId_idx" ON "OrderProduct" ("productId");
CREATE INDEX IF NOT EXISTS "OrderProduct_orderId_idx" ON "OrderProduct" ("orderId");

-- Triggers de updatedAt
CREATE TRIGGER "trg_restaurant_updated_at"
  BEFORE UPDATE ON "Restaurant" FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER "trg_menucategory_updated_at"
  BEFORE UPDATE ON "MenuCategory" FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER "trg_product_updated_at"
  BEFORE UPDATE ON "Product" FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER "trg_order_updated_at"
  BEFORE UPDATE ON "Order" FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER "trg_orderproduct_updated_at"
  BEFORE UPDATE ON "OrderProduct" FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
