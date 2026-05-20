package com.fashionstore.model;

public class Cart {

    private long id;
    private User user;
    private ProductVariant productVariant;
    private int quantity;

    public Cart() {
    }

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }

    public ProductVariant getProductVariant() { return productVariant; }
    public void setProductVariant(ProductVariant productVariant) { this.productVariant = productVariant; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    // Purely derived, no DB logic.
    public double getItemTotal() {
        if (productVariant != null) {
            return productVariant.getPrice() * quantity;
        }
        return 0;
    }
}
