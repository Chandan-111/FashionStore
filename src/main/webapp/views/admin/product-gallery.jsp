<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Gallery — ${product.name} — Admin" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">

<div class="admin-layout">
    <aside class="admin-sidebar">
        <div class="admin-sidebar__logo">FASHIONSTORE<br><span style="font-size:10px;opacity:0.4;font-weight:400;letter-spacing:0.1em;">ADMIN</span></div>
        <a href="${pageContext.request.contextPath}/admin/products" class="admin-nav__item active">Products</a>
        <a href="${pageContext.request.contextPath}/admin/orders" class="admin-nav__item">Orders</a>
    </aside>
    <div class="admin-content">
        <div class="admin-header">
            <div>
                <div class="admin-header__title">Gallery: ${product.name}</div>
                <a href="${pageContext.request.contextPath}/admin/product/edit?id=${product.id}" style="font-size:13px;color:var(--text-muted);">← Back to product</a>
            </div>
        </div>
        <div class="admin-body">
            <!-- Upload Zone -->
            <div class="form-section" style="margin-bottom:32px;">
                <div class="form-section__title">Append Images</div>
                <p style="font-size:13px;color:var(--text-muted);margin-bottom:20px;">Upload multiple images. Each file is validated via Magic Bytes. Files are stored outside webapp for persistence.</p>
                <form action="${pageContext.request.contextPath}/admin/product-gallery" method="POST" enctype="multipart/form-data">
                    <input type="hidden" name="productId" value="${product.id}">
                    <label class="upload-zone">
                        <div class="upload-zone__icon">🖼</div>
                        <div class="upload-zone__text">Click to select images</div>
                        <div class="upload-zone__hint">JPG, PNG, WEBP · Max 5MB per file</div>
                        <input type="file" name="galleryImages" accept="image/png,image/jpeg,image/webp" multiple required style="display:none;" onchange="this.closest('label').querySelector('.upload-zone__text').textContent = this.files.length + ' file(s) selected'">
                    </label>
                    <button type="submit" class="btn btn--primary" style="margin-top:16px;">Upload Images</button>
                </form>
            </div>

            <!-- Gallery Grid -->
            <div class="form-section__title">Current Gallery (${images.size()} images)</div>
            <div class="gallery-grid" style="margin-top:16px;">
                <c:forEach var="img" items="${images}">
                    <div class="gallery-item">
                        <img src="${pageContext.request.contextPath}${img.imageUrl}" alt="Gallery image">
                        <div class="gallery-item__sort">Order: ${img.sortOrder}</div>
                    </div>
                </c:forEach>
                <c:if test="${empty images}">
                    <p style="color:var(--text-muted);font-style:italic;">No images uploaded yet.</p>
                </c:if>
            </div>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
