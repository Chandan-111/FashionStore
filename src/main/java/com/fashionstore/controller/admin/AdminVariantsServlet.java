package com.fashionstore.controller.admin;

import com.fashionstore.dao.ColorDAO;
import com.fashionstore.dao.ProductDAO;
import com.fashionstore.dao.ProductVariantDAO;
import com.fashionstore.dao.SizeDAO;
import com.fashionstore.daoimpl.ColorDAOImpl;
import com.fashionstore.daoimpl.ProductDAOImpl;
import com.fashionstore.daoimpl.ProductVariantDAOImpl;
import com.fashionstore.daoimpl.SizeDAOImpl;
import com.fashionstore.model.Product;
import com.fashionstore.model.ProductVariant;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/product-variants")
public class AdminVariantsServlet extends HttpServlet {
    private final ProductDAO productDAO = new ProductDAOImpl();
    private final ProductVariantDAO variantDAO = new ProductVariantDAOImpl();
    private final SizeDAO sizeDAO = new SizeDAOImpl();
    private final ColorDAO colorDAO = new ColorDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String productIdParam = request.getParameter("productId");
        if (productIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        try {
            long productId = Long.parseLong(productIdParam);
            Product product = productDAO.getProductById(productId);
            if (product == null) {
                response.sendRedirect(request.getContextPath() + "/admin/products");
                return;
            }

            List<ProductVariant> variants = variantDAO.getVariantsByProductId(productId);
            
            request.setAttribute("product", product);
            request.setAttribute("variants", variants);
            request.setAttribute("sizes", sizeDAO.getAllSizes());
            request.setAttribute("colors", colorDAO.getAllColors());
            
            request.getRequestDispatcher("/views/admin/product-variants.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
        }
    }
}
