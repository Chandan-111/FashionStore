package com.fashionstore.dao;

import com.fashionstore.model.Product;
import java.util.List;

public interface WishlistDAO {
    boolean addToWishlist(long userId, long productId);
    boolean removeFromWishlist(long userId, long productId);
    List<Product> getWishlistByUserId(long userId);
    boolean exists(long userId, long productId);
}
