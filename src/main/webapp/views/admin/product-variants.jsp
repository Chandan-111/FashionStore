<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Manage Variants — Admin" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">

<div class="admin-layout">
    <aside class="admin-sidebar">
        <div class="admin-sidebar__logo">FASHIONSTORE<br><span style="font-size:10px;opacity:0.4;font-weight:400;letter-spacing:0.1em;">ADMIN</span></div>
        <div class="admin-sidebar__label">Catalog</div>
        <a href="${pageContext.request.contextPath}/admin/products" class="admin-nav__item active">
            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg>
            Products
        </a>
        <a href="${pageContext.request.contextPath}/admin/orders" class="admin-nav__item">
            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M6 2L3 6v14a2 2 0 002 2h14a2 2 0 002-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 01-8 0"/></svg>
            Orders
        </a>
    </aside>

    <div class="admin-content">
        <div class="admin-header">
            <div>
                <div class="admin-header__title">Variants: ${product.name}</div>
                <a href="${pageContext.request.contextPath}/admin/product/edit?id=${product.id}" style="font-size:13px;color:var(--text-muted);">← Back to product</a>
            </div>
            <a href="${pageContext.request.contextPath}/admin/product-gallery?productId=${product.id}" class="btn btn--ghost btn--sm">Manage Gallery</a>
        </div>
        <div class="admin-body">

            <!-- Existing Variants -->
            <div class="admin-table-wrap" style="margin-bottom:32px;">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>SKU</th>
                            <th>Size</th>
                            <th>Color</th>
                            <th>Price</th>
                            <th>Stock</th>
                            <th>Status</th>
                            <th>Update</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="v" items="${variants}">
                            <tr>
                                <td><code style="font-size:12px;background:var(--surface);padding:3px 8px;border-radius:4px;">${v.sku}</code></td>
                                <td>${v.size.name}</td>
                                <td>
                                    <div style="display:flex;align-items:center;gap:8px;">
                                        <span style="display:inline-block;width:14px;height:14px;border-radius:50%;background:${v.color.hexCode};border:1px solid var(--outline);"></span>
                                        ${v.color.name}
                                    </div>
                                </td>
                                <form action="${pageContext.request.contextPath}/admin/product-variant/update" method="POST">
                                    <input type="hidden" name="variantId" value="${v.id}">
                                    <input type="hidden" name="productId" value="${product.id}">
                                    <td><input type="number" class="variant-price-input" name="price" value="${v.price}" step="0.01" min="0" required></td>
                                    <td><input type="number" class="variant-stock-input" name="stock" value="${v.stock}" min="0" required></td>
                                    <td><span class="badge ${v.active ? 'badge--active' : 'badge--inactive'}">${v.active ? 'Active' : 'Inactive'}</span></td>
                                    <td><button type="submit" class="btn btn--ghost btn--sm">Save</button></td>
                                </form>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty variants}">
                            <tr><td colspan="7" style="text-align:center;padding:32px;color:var(--text-muted);">No variants yet. Add one below.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>

            <!-- Add Variant Form -->
            <div class="add-variant-form">
                <div class="add-variant-form__title">Add Physical Variant</div>
                <p style="font-size:13px;color:var(--text-muted);margin-bottom:20px;">Map exactly one physical inventory combination. Validates for duplicate SKU and Size+Color uniqueness before saving.</p>
                <form action="${pageContext.request.contextPath}/admin/product-variant/add" method="POST">
                    <input type="hidden" name="productId" value="${product.id}">
                    <div class="variant-form-grid">
                        <div class="input-group">
                            <label class="input-label">Size</label>
                            <select name="sizeId" class="input" required>
                                <option value="">— Select Size —</option>
                                <c:forEach var="s" items="${sizes}">
                                    <option value="${s.id}">${s.name}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="input-group">
                            <label class="input-label">Color</label>
                            <select name="colorId" class="input" required>
                                <option value="">— Select Color —</option>
                                <c:forEach var="col" items="${colors}">
                                    <option value="${col.id}">${col.name}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="input-group">
                            <label class="input-label">SKU (Globally Unique)</label>
                            <input type="text" name="sku" class="input" required placeholder="e.g. HOOD-BLK-M">
                        </div>
                        <div class="input-group">
                            <label class="input-label">Price (₹)</label>
                            <input type="number" name="price" class="input" step="0.01" min="0" required placeholder="0.00">
                        </div>
                        <div class="input-group">
                            <label class="input-label">Initial Stock</label>
                            <input type="number" name="stock" class="input" min="0" required placeholder="0" value="0">
                        </div>
                    </div>
                    <button type="submit" class="btn btn--primary" style="margin-top:20px;">Add Variant</button>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
