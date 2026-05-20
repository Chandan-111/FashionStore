package com.fashionstore.controller.admin;

import com.fashionstore.dao.ProductDAO;
import com.fashionstore.daoimpl.ProductDAOImpl;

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

// Strict limits against massive payload attacks
@WebServlet("/admin/product/thumbnail")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
    maxFileSize = 1024 * 1024 * 5,      // 5 MB max per file
    maxRequestSize = 1024 * 1024 * 6    // 6 MB max request payload
)
public class AdminProductThumbnailServlet extends HttpServlet {
    private final ProductDAO productDAO = new ProductDAOImpl();
    private static final String UPLOAD_DIR = "C:/fashionstore/uploads";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String idParam = request.getParameter("productId");
        if (idParam == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }
        long productId;
        try {
            productId = Long.parseLong(idParam);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        Part filePart = request.getPart("thumbnail");
        if (filePart == null || filePart.getSize() == 0) {
            request.getSession().setAttribute("error", "Please select a file to upload.");
            response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + productId);
            return;
        }

        // 1. Basic Content-Type Validation
        String mimeType = filePart.getContentType();
        if (mimeType == null || (!mimeType.equals("image/jpeg") && !mimeType.equals("image/png") && !mimeType.equals("image/webp"))) {
            request.getSession().setAttribute("error", "Invalid file type. Only JPG, PNG, and WEBP are allowed.");
            response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + productId);
            return;
        }

        // 2. Magic Byte Validation (Read first 4 bytes to detect fake mime-types)
        try (InputStream is = filePart.getInputStream()) {
            byte[] magicBytes = new byte[4];
            if (is.read(magicBytes) < 4) {
                request.getSession().setAttribute("error", "File is too small or corrupt.");
                response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + productId);
                return;
            }
            
            boolean isJpeg = magicBytes[0] == (byte) 0xFF && magicBytes[1] == (byte) 0xD8;
            boolean isPng = magicBytes[0] == (byte) 0x89 && magicBytes[1] == (byte) 0x50 && magicBytes[2] == (byte) 0x4E && magicBytes[3] == (byte) 0x47;
            boolean isWebp = magicBytes[0] == (byte) 0x52 && magicBytes[1] == (byte) 0x49 && magicBytes[2] == (byte) 0x46 && magicBytes[3] == (byte) 0x46; // RIFF...

            if (!isJpeg && !isPng && !isWebp) {
                request.getSession().setAttribute("error", "File signature mismatch. Potential malicious payload rejected.");
                response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + productId);
                return;
            }
        }

        // 3. Extension & UUID generation (Never trust original filename)
        String originalName = filePart.getSubmittedFileName();
        String extension = "";
        if (originalName != null && originalName.lastIndexOf('.') > 0) {
            extension = originalName.substring(originalName.lastIndexOf('.')).toLowerCase();
        }
        if (!extension.equals(".jpg") && !extension.equals(".jpeg") && !extension.equals(".png") && !extension.equals(".webp")) {
            request.getSession().setAttribute("error", "Invalid file extension.");
            response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + productId);
            return;
        }

        String safeFileName = UUID.randomUUID().toString() + extension;
        
        File uploadDir = new File(UPLOAD_DIR);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }
        
        File file = new File(uploadDir, safeFileName);

        // 4. Write to External Filesystem safely
        try (InputStream is = filePart.getInputStream()) {
            Files.copy(is, file.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }

        // 5. Save Relative Path to DB
        String relativePath = "/uploads/" + safeFileName;
        boolean success = productDAO.updateProductThumbnail(productId, relativePath);

        if (success) {
            request.getSession().setAttribute("success", "Thumbnail uploaded successfully.");
        } else {
            request.getSession().setAttribute("error", "Failed to update product thumbnail in database.");
        }

        response.sendRedirect(request.getContextPath() + "/admin/product/edit?id=" + productId);
    }
}
