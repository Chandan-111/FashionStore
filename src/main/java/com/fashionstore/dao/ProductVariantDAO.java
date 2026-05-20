package com.fashionstore.dao;

import com.fashionstore.model.ProductVariant;
import java.util.List;

public interface ProductVariantDAO {
    List<ProductVariant> getVariantsByProductId(long productId); // Joins Size and Color (N+1 safe)
    ProductVariant getVariantById(long variantId);
    boolean existsBySku(String sku);
    boolean existsByCombination(long productId, long sizeId, long colorId);
    boolean addVariant(ProductVariant variant);
    boolean updateVariantStockAndPrice(long variantId, int newStock, double newPrice);
}
