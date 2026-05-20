<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Edit Product — Admin" scope="request"/>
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
                <div class="admin-header__title">Edit: ${product.name}</div>
                <a href="${pageContext.request.contextPath}/admin/products" style="font-size:13px;color:var(--text-muted);">← Back to catalog</a>
            </div>
            <span class="badge ${product.active ? 'badge--active' : 'badge--inactive'}">${product.active ? 'Active' : 'Inactive'}</span>
        </div>
        <div class="admin-body">
            <div style="display:grid;grid-template-columns:1fr 320px;gap:28px;align-items:start;">

                <!-- Base Details Form -->
                <div>
                    <div class="form-section">
                        <div class="form-section__title">Base Details</div>
                        <p style="font-size:12px;color:var(--text-muted);margin-bottom:20px;">Slug: <code>${product.slug}</code> (Immutable)</p>
                        <form action="${pageContext.request.contextPath}/admin/product/edit" method="POST" data-validate style="display:flex;flex-direction:column;gap:20px;">
                            <input type="hidden" name="id" value="${product.id}">
                            <div class="input-group">
                                <label class="input-label" for="name">Product Name</label>
                                <input type="text" id="name" name="name" class="input" value="${product.name}" required>
                                <span class="input-error-msg"></span>
                            </div>
                            <div class="input-group">
                                <label class="input-label" for="brand">Brand</label>
                                <input type="text" id="brand" name="brand" class="input" value="${product.brand}">
                            </div>
                            <div class="input-group">
                                <label class="input-label" for="categoryId">Category</label>
                                <select id="categoryId" name="categoryId" class="input" required>
                                    <c:forEach var="cat" items="${categories}">
                                        <option value="${cat.id}" ${product.category.id == cat.id ? 'selected' : ''}>${cat.name}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="input-group">
                                <label class="input-label" for="description">Description</label>
                                <textarea id="description" name="description" class="input" rows="5" style="resize:vertical;">${product.description}</textarea>
                            </div>
                            <label style="display:flex;align-items:center;gap:10px;cursor:pointer;font-size:14px;">
                                <input type="checkbox" name="isActive" value="true" ${product.active ? 'checked' : ''} style="width:16px;height:16px;accent-color:var(--black);">
                                Active (Visible to customers)
                            </label>
                            <button type="submit" class="btn btn--primary">Save Details</button>
                        </form>
                    </div>
                </div>

                <!-- Right: Thumbnail + Operations -->
                <div>
                    <!-- Thumbnail -->
                    <div class="form-section" style="margin-bottom:20px;">
                        <div class="form-section__title">Thumbnail</div>
                        <c:choose>
                            <c:when test="${not empty product.thumbnailUrl}">
                                <img src="${pageContext.request.contextPath}${product.thumbnailUrl}" alt="Thumbnail" style="width:100%;aspect-ratio:3/4;object-fit:cover;border-radius:var(--radius-sm);margin-bottom:16px;">
                            </c:when>
                            <c:otherwise>
                                <div style="width:100%;aspect-ratio:3/4;background:var(--surface);border-radius:var(--radius-sm);display:flex;align-items:center;justify-content:center;font-size:13px;color:var(--text-muted);margin-bottom:16px;">No thumbnail</div>
                            </c:otherwise>
                        </c:choose>
                        <form action="${pageContext.request.contextPath}/admin/product/thumbnail" method="POST" enctype="multipart/form-data" style="display:flex;flex-direction:column;gap:12px;">
                            <input type="hidden" name="productId" value="${product.id}">
                            <input type="file" name="thumbnail" accept="image/png,image/jpeg,image/webp" required class="input" style="padding:8px;">
                            <button type="submit" class="btn btn--outline btn--full btn--sm">Upload New Thumbnail</button>
                        </form>
                    </div>

                    <!-- Module Links -->
                    <div class="form-section">
                        <div class="form-section__title">Operational Modules</div>
                        <div style="display:flex;flex-direction:column;gap:10px;">
                            <a href="${pageContext.request.contextPath}/admin/product-variants?productId=${product.id}" class="btn btn--primary btn--full">Manage Variants & Stock</a>
                            <a href="${pageContext.request.contextPath}/admin/product-gallery?productId=${product.id}" class="btn btn--outline btn--full">Manage Gallery Images</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
