package com.fashionstore.dao;

import java.util.List;
import com.fashionstore.model.Product;

public interface ProductDAO {
    // User endpoints
    List<Product> getAllProducts(); // Only active
    Product getProductById(long id);
    Product getProductBySlug(String slug);
    List<Product> getDiscoveredProducts(String keyword, Long categoryId, Long sizeId, Long colorId, String sort, int limit, int offset);
    int getTotalDiscoveredProductsCount(String keyword, Long categoryId, Long sizeId, Long colorId);

    // Admin endpoints
    List<Product> getAllAdminProducts(); // Both active and inactive
    boolean addProduct(Product product); // Generates slug
    boolean updateProduct(Product product); // Edits basic fields and activation state
    boolean updateProductThumbnail(long productId, String thumbnailRelativePath); 
    boolean deleteProduct(long id); // Equivalent to setting active = false
}
