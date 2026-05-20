package com.fashionstore.dao;

import com.fashionstore.model.ProductImage;
import java.util.List;

public interface ProductImageDAO {
    List<ProductImage> getImagesByProductId(long productId);
    boolean addImage(long productId, String imageUrl, int sortOrder);
}
