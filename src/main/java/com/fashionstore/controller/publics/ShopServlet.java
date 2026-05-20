package com.fashionstore.controller.publics;

import com.fashionstore.dao.CategoryDAO;
import com.fashionstore.dao.ColorDAO;
import com.fashionstore.dao.ProductDAO;
import com.fashionstore.dao.SizeDAO;
import com.fashionstore.daoimpl.CategoryDAOImpl;
import com.fashionstore.daoimpl.ColorDAOImpl;
import com.fashionstore.daoimpl.ProductDAOImpl;
import com.fashionstore.daoimpl.SizeDAOImpl;
import com.fashionstore.model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/shop")
public class ShopServlet extends HttpServlet {
    private final ProductDAO productDAO = new ProductDAOImpl();
    private final CategoryDAO categoryDAO = new CategoryDAOImpl();
    private final SizeDAO sizeDAO = new SizeDAOImpl();
    private final ColorDAO colorDAO = new ColorDAOImpl();
    
    private static final int ITEMS_PER_PAGE = 12;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. Parse Search and Filter Parameters
        String keyword = request.getParameter("q");
        String categoryParam = request.getParameter("category");
        String sizeParam = request.getParameter("size");
        String colorParam = request.getParameter("color");
        String sortParam = request.getParameter("sort");
        String pageParam = request.getParameter("page");

        Long categoryId = parseLongOrNull(categoryParam);
        Long sizeId = parseLongOrNull(sizeParam);
        Long colorId = parseLongOrNull(colorParam);
        
        int page = 1;
        if (pageParam != null) {
            try {
                page = Integer.parseInt(pageParam);
                if (page < 1) page = 1;
            } catch (NumberFormatException ignored) {}
        }
        
        int offset = (page - 1) * ITEMS_PER_PAGE;

        // 2. Fetch Discovery Data (Products + Count)
        List<Product> products = productDAO.getDiscoveredProducts(keyword, categoryId, sizeId, colorId, sortParam, ITEMS_PER_PAGE, offset);
        int totalProducts = productDAO.getTotalDiscoveredProductsCount(keyword, categoryId, sizeId, colorId);
        int totalPages = (int) Math.ceil((double) totalProducts / ITEMS_PER_PAGE);

        // 3. Fetch Filter Options for Sidebar
        request.setAttribute("categories", categoryDAO.getAllCategories());
        request.setAttribute("sizes", sizeDAO.getAllSizes());
        request.setAttribute("colors", colorDAO.getAllColors());

        // 4. Inject State and Results
        request.setAttribute("products", products);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalProducts", totalProducts);

        // 5. Persist Filter State in JSP
        request.setAttribute("q", keyword);
        request.setAttribute("selectedCategoryId", categoryId);
        request.setAttribute("selectedSizeId", sizeId);
        request.setAttribute("selectedColorId", colorId);
        request.setAttribute("selectedSort", sortParam);

        request.getRequestDispatcher("/views/shop.jsp").forward(request, response);
    }
    
    private Long parseLongOrNull(String val) {
        if (val == null || val.trim().isEmpty()) return null;
        try { return Long.parseLong(val); } catch (NumberFormatException e) { return null; }
    }
}
