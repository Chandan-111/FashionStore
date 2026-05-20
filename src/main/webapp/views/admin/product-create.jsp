<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Create Product — Admin" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">

<div class="admin-layout">
    <aside class="admin-sidebar">
        <div class="admin-sidebar__logo">FASHIONSTORE<br><span style="font-size:10px;opacity:0.4;font-weight:400;letter-spacing:0.1em;">ADMIN</span></div>
        <div class="admin-sidebar__label">Catalog</div>
        <a href="${pageContext.request.contextPath}/admin/products"   class="admin-nav__item active">Products</a>
        <a href="${pageContext.request.contextPath}/admin/categories" class="admin-nav__item">Categories</a>
        <div class="admin-sidebar__label">Sales</div>
        <a href="${pageContext.request.contextPath}/admin/orders"     class="admin-nav__item">Orders</a>
    </aside>

    <div class="admin-content">
        <div class="admin-header">
            <div>
                <div class="admin-header__title">Create Product</div>
                <a href="${pageContext.request.contextPath}/admin/products" style="font-size:13px;color:var(--text-muted);">← Back to catalog</a>
            </div>
        </div>

        <div class="admin-body">
            <div style="max-width:640px;">

                <%-- ── Flash error ──────────────────────────────────────────────── --%>
                <c:if test="${not empty error}">
                    <div style="background:var(--error-bg);color:var(--error);border-radius:var(--radius-sm);padding:14px 18px;margin-bottom:20px;font-size:14px;">
                        ⚠ ${error}
                    </div>
                </c:if>

                <%-- ── Empty-category infrastructure warning ───────────────────── --%>
                <c:if test="${categoriesEmpty}">
                    <div style="background:#fff8e1;border:1.5px solid #f59e0b;border-radius:var(--radius-sm);padding:16px 20px;margin-bottom:24px;">
                        <strong style="color:#92400e;font-size:14px;">⚠ No categories available</strong>
                        <p style="color:#92400e;font-size:13px;margin-top:6px;margin-bottom:12px;">
                            Products cannot be created without at least one category.
                            Please add categories before creating products.
                        </p>
                        <a href="${pageContext.request.contextPath}/admin/categories"
                           class="btn btn--outline btn--sm">Manage Categories →</a>
                    </div>
                </c:if>

                <div class="form-section">
                    <div class="form-section__title">Base Product Details</div>
                    <p style="font-size:13px;color:var(--text-muted);margin-bottom:20px;">
                        Variants, stock, and images are managed separately after base product creation.
                    </p>

                    <form action="${pageContext.request.contextPath}/admin/product/new"
                          method="POST" data-validate style="display:flex;flex-direction:column;gap:20px;">

                        <%-- Product Name --%>
                        <div class="input-group">
                            <label class="input-label" for="name">Product Name</label>
                            <input type="text" id="name" name="name" class="input" required
                                   placeholder="e.g. Slim Fit Hoodie"
                                   value="${not empty param.name ? param.name : ''}">
                            <span class="input-error-msg"></span>
                        </div>

                        <%-- Brand --%>
                        <div class="input-group">
                            <label class="input-label" for="brand">Brand</label>
                            <input type="text" id="brand" name="brand" class="input"
                                   placeholder="e.g. Acme Co."
                                   value="${not empty param.brand ? param.brand : ''}">
                        </div>

                        <%-- Category --%>
                        <div class="input-group">
                            <label class="input-label" for="categoryId">
                                Category
                                <c:if test="${not categoriesEmpty}">
                                    <a href="${pageContext.request.contextPath}/admin/categories"
                                       style="font-size:11px;color:var(--text-muted);margin-left:8px;text-decoration:underline;">
                                        Manage categories
                                    </a>
                                </c:if>
                            </label>

                            <select id="categoryId" name="categoryId" class="input" required
                                    <c:if test="${categoriesEmpty}">disabled</c:if>>
                                <option value="">— Select Category —</option>
                                <c:forEach var="cat" items="${categories}">
                                    <%-- Preserve selected value after validation failure --%>
                                    <option value="${cat.id}"
                                        <c:if test="${cat.id == selectedCategoryId}">selected</c:if>>
                                        ${cat.name}
                                    </option>
                                </c:forEach>
                            </select>
                            <span class="input-error-msg"></span>
                        </div>

                        <%-- Description --%>
                        <div class="input-group">
                            <label class="input-label" for="description">Description</label>
                            <textarea id="description" name="description" class="input"
                                      rows="5" style="resize:vertical;"
                                      placeholder="Product description...">${not empty param.description ? param.description : ''}</textarea>
                        </div>

                        <%-- Active toggle --%>
                        <label style="display:flex;align-items:center;gap:10px;cursor:pointer;font-size:14px;">
                            <input type="checkbox" name="isActive" value="true" checked
                                   style="width:16px;height:16px;accent-color:var(--black);">
                            Active <span style="color:var(--text-muted);font-size:13px;">(Visible to customers immediately)</span>
                        </label>

                        <%-- Submit — disabled when no categories exist --%>
                        <button type="submit" class="btn btn--primary btn--lg"
                                <c:if test="${categoriesEmpty}">disabled title="Add categories first"</c:if>>
                            Create Product →
                        </button>

                    </form>
                </div>

            </div>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
