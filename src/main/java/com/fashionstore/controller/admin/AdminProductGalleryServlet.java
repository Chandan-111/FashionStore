package com.fashionstore.controller.admin;

import com.fashionstore.dao.ProductDAO;
import com.fashionstore.dao.ProductImageDAO;
import com.fashionstore.daoimpl.ProductDAOImpl;
import com.fashionstore.daoimpl.ProductImageDAOImpl;
import com.fashionstore.model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

// Gallery allows multiple uploads, so payload limits are higher but still strictly bound.
@WebServlet("/admin/product-gallery")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
    maxFileSize = 1024 * 1024 * 5,      // 5 MB max per file
    maxRequestSize = 1024 * 1024 * 15   // 15 MB max total request payload for multi-file
)
public class AdminProductGalleryServlet extends HttpServlet {
    private final ProductDAO productDAO = new ProductDAOImpl();
    private final ProductImageDAO imageDAO = new ProductImageDAOImpl();
    private static final String UPLOAD_DIR = "C:/fashionstore/uploads";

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

            request.setAttribute("product", product);
            request.setAttribute("images", imageDAO.getImagesByProductId(productId));
            
            request.getRequestDispatcher("/views/admin/product-gallery.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String productIdParam = request.getParameter("productId");
        if (productIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }
        
        long productId;
        try {
            productId = Long.parseLong(productIdParam);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        int uploadedCount = 0;
        File uploadDir = new File(UPLOAD_DIR);
        if (!uploadDir.exists()) uploadDir.mkdirs();

        for (Part filePart : request.getParts()) {
            if (filePart.getName().equals("galleryImages") && filePart.getSize() > 0) {
                
                // 1. MIME Validation
                String mimeType = filePart.getContentType();
                if (mimeType == null || (!mimeType.equals("image/jpeg") && !mimeType.equals("image/png") && !mimeType.equals("image/webp"))) {
                    continue; // Skip invalid types gracefully in batch
                }

                // 2. Magic Bytes
                try (InputStream is = filePart.getInputStream()) {
                    byte[] magicBytes = new byte[4];
                    if (is.read(magicBytes) < 4) continue;
                    
                    boolean isJpeg = magicBytes[0] == (byte) 0xFF && magicBytes[1] == (byte) 0xD8;
                    boolean isPng = magicBytes[0] == (byte) 0x89 && magicBytes[1] == (byte) 0x50 && magicBytes[2] == (byte) 0x4E && magicBytes[3] == (byte) 0x47;
                    boolean isWebp = magicBytes[0] == (byte) 0x52 && magicBytes[1] == (byte) 0x49 && magicBytes[2] == (byte) 0x46 && magicBytes[3] == (byte) 0x46; // RIFF...

                    if (!isJpeg && !isPng && !isWebp) continue; // Reject payload
                }

                // 3. Extension & UUID
                String originalName = filePart.getSubmittedFileName();
                String extension = "";
                if (originalName != null && originalName.lastIndexOf('.') > 0) {
                    extension = originalName.substring(originalName.lastIndexOf('.')).toLowerCase();
                }
                if (!extension.equals(".jpg") && !extension.equals(".jpeg") && !extension.equals(".png") && !extension.equals(".webp")) {
                    continue;
                }

                String safeFileName = UUID.randomUUID().toString() + extension;
                File file = new File(uploadDir, safeFileName);

                // 4. Write
                try (InputStream is = filePart.getInputStream()) {
                    Files.copy(is, file.toPath(), StandardCopyOption.REPLACE_EXISTING);
                }

                // 5. Save DB (Append-Only Strategy)
                String relativePath = "/uploads/" + safeFileName;
                imageDAO.addImage(productId, relativePath, uploadedCount * 10);
                uploadedCount++;
            }
        }

        if (uploadedCount > 0) {
            request.getSession().setAttribute("success", uploadedCount + " images uploaded and appended to gallery successfully.");
        } else {
            request.getSession().setAttribute("error", "No valid images were uploaded. Check file types.");
        }
        
        response.sendRedirect(request.getContextPath() + "/admin/product-gallery?productId=" + productId);
    }
}
