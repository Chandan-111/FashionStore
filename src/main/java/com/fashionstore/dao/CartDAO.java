package com.fashionstore.dao;

import com.fashionstore.model.Cart;
import java.util.List;

public interface CartDAO {
    List<Cart> getCartByUserId(long userId);
    boolean addToCart(long userId, long variantId, int quantity);
    boolean updateQuantity(long cartId, long userId, int newQuantity);
    boolean removeCartItem(long cartId, long userId);
    boolean clearCart(long userId);
}
