package com.fashionstore.controller.admin;

import com.fashionstore.dao.ProductVariantDAO;
import com.fashionstore.daoimpl.ProductVariantDAOImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/product-variant/update")
public class AdminVariantUpdateServlet extends HttpServlet {
    private final ProductVariantDAO variantDAO = new ProductVariantDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String variantIdParam = request.getParameter("variantId");
        String productIdParam = request.getParameter("productId");
        String priceParam = request.getParameter("price");
        String stockParam = request.getParameter("stock");

        if (variantIdParam == null || productIdParam == null || priceParam == null || stockParam == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        try {
            long variantId = Long.parseLong(variantIdParam);
            long productId = Long.parseLong(productIdParam);
            double price = Double.parseDouble(priceParam);
            int stock = Integer.parseInt(stockParam);

            // Domain invariants validation
            if (price < 0 || stock < 0) {
                request.getSession().setAttribute("error", "Price and Stock must be exactly 0 or greater. Negative values are forbidden.");
                response.sendRedirect(request.getContextPath() + "/admin/product-variants?productId=" + productId);
                return;
            }

            boolean success = variantDAO.updateVariantStockAndPrice(variantId, stock, price);
            if (success) {
                request.getSession().setAttribute("success", "Variant stock and price updated successfully.");
            } else {
                request.getSession().setAttribute("error", "Failed to update variant.");
            }
            response.sendRedirect(request.getContextPath() + "/admin/product-variants?productId=" + productId);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
        }
    }
}
