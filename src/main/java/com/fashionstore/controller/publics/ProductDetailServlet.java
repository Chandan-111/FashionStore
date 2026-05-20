package com.fashionstore.controller.publics;

import com.fashionstore.dao.ProductDAO;
import com.fashionstore.dao.ProductVariantDAO;
import com.fashionstore.daoimpl.ProductDAOImpl;
import com.fashionstore.daoimpl.ProductVariantDAOImpl;
import com.fashionstore.model.Product;
import com.fashionstore.model.ProductVariant;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/product")
public class ProductDetailServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAOImpl();
    private final ProductVariantDAO variantDAO = new ProductVariantDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String slug = request.getParameter("slug");

        if (slug == null || slug.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/shop");
            return;
        }

        Product product = productDAO.getProductBySlug(slug.trim());

        if (product == null) {
            response.sendRedirect(request.getContextPath() + "/shop");
            return;
        }

        List<ProductVariant> variants = variantDAO.getVariantsByProductId(product.getId());

        request.setAttribute("product", product);
        request.setAttribute("variants", variants);

        request.getRequestDispatcher("/views/product-detail.jsp").forward(request, response);
    }
}
