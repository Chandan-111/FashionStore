package com.fashionstore.controller.user;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;
import java.io.IOException;

/**
 * Redirect stub — superseded by ProductDetailServlet at /product?slug=.
 */
@WebServlet("/user/product")
public class ProductServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String slug = request.getParameter("slug");
        if (slug != null && !slug.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/product?slug=" + slug);
        } else {
            response.sendRedirect(request.getContextPath() + "/shop");
        }
    }
}
