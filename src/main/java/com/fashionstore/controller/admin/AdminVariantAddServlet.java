package com.fashionstore.controller.admin;

import com.fashionstore.dao.ProductVariantDAO;
import com.fashionstore.daoimpl.ProductVariantDAOImpl;
import com.fashionstore.model.Color;
import com.fashionstore.model.Product;
import com.fashionstore.model.ProductVariant;
import com.fashionstore.model.Size;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/product-variant/add")
public class AdminVariantAddServlet extends HttpServlet {
    private final ProductVariantDAO variantDAO = new ProductVariantDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String productIdParam = request.getParameter("productId");
        String sizeIdParam = request.getParameter("sizeId");
        String colorIdParam = request.getParameter("colorId");
        String sku = request.getParameter("sku");
        String priceParam = request.getParameter("price");
        String stockParam = request.getParameter("stock");

        if (productIdParam == null || sizeIdParam == null || colorIdParam == null || sku == null || sku.trim().isEmpty()) {
            request.getSession().setAttribute("error", "All fields are required.");
            response.sendRedirect(request.getContextPath() + "/admin/product-variants?productId=" + productIdParam);
            return;
        }

        try {
            long productId = Long.parseLong(productIdParam);
            long sizeId = Long.parseLong(sizeIdParam);
            long colorId = Long.parseLong(colorIdParam);
            double price = Double.parseDouble(priceParam);
            int stock = Integer.parseInt(stockParam);

            // Domain invariants validation (Stock/Price >= 0)
            if (price < 0 || stock < 0) {
                request.getSession().setAttribute("error", "Price and Stock must be exactly 0 or greater. Negative values are forbidden.");
                response.sendRedirect(request.getContextPath() + "/admin/product-variants?productId=" + productId);
                return;
            }

            // Exists Validation (Avoid Exception-Driven UX)
            if (variantDAO.existsByCombination(productId, sizeId, colorId)) {
                request.getSession().setAttribute("error", "This Size + Color combination already exists for this product. You cannot duplicate physical variants.");
                response.sendRedirect(request.getContextPath() + "/admin/product-variants?productId=" + productId);
                return;
            }

            if (variantDAO.existsBySku(sku.trim())) {
                request.getSession().setAttribute("error", "The SKU '" + sku.trim() + "' is already in use globally. SKUs must be unique.");
                response.sendRedirect(request.getContextPath() + "/admin/product-variants?productId=" + productId);
                return;
            }

            // Validated. Create Variant.
            ProductVariant v = new ProductVariant();
            Product p = new Product(); p.setId(productId); v.setProduct(p);
            Size s = new Size(); s.setId(sizeId); v.setSize(s);
            Color c = new Color(); c.setId(colorId); v.setColor(c);
            v.setSku(sku.trim());
            v.setPrice(price);
            v.setStock(stock);
            v.setActive(true);

            boolean success = variantDAO.addVariant(v);
            if (success) {
                request.getSession().setAttribute("success", "Physical variant added successfully.");
            } else {
                request.getSession().setAttribute("error", "Failed to add variant. Database constraint violation or missing parent product.");
            }
            response.sendRedirect(request.getContextPath() + "/admin/product-variants?productId=" + productId);

        } catch (NumberFormatException e) {
            request.getSession().setAttribute("error", "Invalid numeric format for IDs, price, or stock.");
            response.sendRedirect(request.getContextPath() + "/admin/products");
        }
    }
}
