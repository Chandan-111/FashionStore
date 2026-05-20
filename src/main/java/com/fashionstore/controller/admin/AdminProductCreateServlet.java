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
import java.util.List;

@WebServlet("/admin/product/new")
public class AdminProductCreateServlet extends HttpServlet {
    private final ProductDAO productDAO = new ProductDAOImpl();
    private final CategoryDAO categoryDAO = new CategoryDAOImpl();

    // ── GET: render the creation form ──────────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Category> categories = categoryDAO.getAllCategories();
        request.setAttribute("categories", categories);
        request.setAttribute("categoriesEmpty", categories.isEmpty());

        // Restore previously selected category after validation failure redirect
        String selectedCategoryId = request.getParameter("selectedCategoryId");
        if (selectedCategoryId != null) {
            request.setAttribute("selectedCategoryId", selectedCategoryId);
        }

        // Flash error from session (set after PRG redirect)
        HttpSession session = request.getSession(false);
        if (session != null) {
            String err = (String) session.getAttribute("error");
            if (err != null) {
                request.setAttribute("error", err);
                session.removeAttribute("error");
            }
        }

        request.getRequestDispatcher("/views/admin/product-create.jsp").forward(request, response);
    }

    // ── POST: process form submission ──────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name           = request.getParameter("name");
        String description    = request.getParameter("description");
        String brand          = request.getParameter("brand");
        String categoryIdParam = request.getParameter("categoryId");
        boolean isActive      = "true".equals(request.getParameter("isActive"));

        // ── Server-side validation ────────────────────────────────────────
        if (name == null || name.trim().isEmpty()) {
            request.getSession().setAttribute("error", "Product name is required.");
            response.sendRedirect(request.getContextPath() + "/admin/product/new");
            return;
        }

        // Reject null / blank / non-numeric categoryId — do not trust the dropdown alone
        if (categoryIdParam == null || categoryIdParam.trim().isEmpty()) {
            request.getSession().setAttribute("error", "Category selection is required.");
            response.sendRedirect(request.getContextPath() + "/admin/product/new");
            return;
        }

        long categoryId;
        try {
            categoryId = Long.parseLong(categoryIdParam.trim());
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("error", "Invalid category selected.");
            response.sendRedirect(request.getContextPath() + "/admin/product/new");
            return;
        }

        // Verify the category actually exists in the DB
        Category category = categoryDAO.getCategoryById(categoryId);
        if (category == null) {
            request.getSession().setAttribute("error", "Selected category does not exist.");
            response.sendRedirect(request.getContextPath() + "/admin/product/new");
            return;
        }

        // ── Build and persist product ─────────────────────────────────────
        Product p = new Product();
        p.setName(name.trim());
        p.setDescription(description != null ? description.trim() : "");
        p.setBrand(brand != null ? brand.trim() : "");
        p.setCategory(category);
        p.setActive(isActive);

        boolean success = productDAO.addProduct(p);

        if (success) {
            // PRG: forward to edit page for variants/images/uploads
            response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + p.getId());
        } else {
            request.getSession().setAttribute("error", "Failed to create product. A product with that name may already exist.");
            response.sendRedirect(request.getContextPath() + "/admin/product/new");
        }
    }
}
