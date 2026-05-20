package com.fashionstore.controller.admin;

import com.fashionstore.dao.CategoryDAO;
import com.fashionstore.dao.ProductDAO;
import com.fashionstore.daoimpl.CategoryDAOImpl;
import com.fashionstore.daoimpl.ProductDAOImpl;
import com.fashionstore.model.Category;
import com.fashionstore.model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/product/edit")
public class AdminProductEditServlet extends HttpServlet {
    private final ProductDAO productDAO = new ProductDAOImpl();
    private final CategoryDAO categoryDAO = new CategoryDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        try {
            long productId = Long.parseLong(idParam);
            Product p = productDAO.getProductById(productId);
            if (p == null) {
                response.sendRedirect(request.getContextPath() + "/admin/products");
                return;
            }

            request.setAttribute("product", p);
            request.setAttribute("categories", categoryDAO.getAllCategories());
            request.getRequestDispatcher("/views/admin/product-edit.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        String name = request.getParameter("name");
        String description = request.getParameter("description");
        String brand = request.getParameter("brand");
        String categoryIdParam = request.getParameter("categoryId");
        boolean isActive = "true".equals(request.getParameter("isActive"));

        if (idParam == null || name == null || name.trim().isEmpty() || categoryIdParam == null) {
            request.getSession().setAttribute("error", "Name and Category are required.");
            response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + idParam);
            return;
        }

        try {
            long productId = Long.parseLong(idParam);
            
            Product p = new Product();
            p.setId(productId);
            p.setName(name.trim());
            p.setDescription(description != null ? description.trim() : "");
            p.setBrand(brand != null ? brand.trim() : "");
            
            Category c = new Category();
            c.setId(Long.parseLong(categoryIdParam));
            p.setCategory(c);
            p.setActive(isActive); // This allows soft deactivation

            boolean success = productDAO.updateProduct(p);
            
            if (success) {
                request.getSession().setAttribute("success", "Product details updated successfully.");
            } else {
                request.getSession().setAttribute("error", "Failed to update product details.");
            }
            response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + productId);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
        }
    }
}
