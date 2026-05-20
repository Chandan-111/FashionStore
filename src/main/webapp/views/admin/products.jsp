<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Products — Admin" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">

<div class="admin-layout">
    <!-- Sidebar -->
    <aside class="admin-sidebar">
        <div class="admin-sidebar__logo">FASHIONSTORE<br><span style="font-size:10px;opacity:0.4;font-weight:400;letter-spacing:0.1em;">ADMIN</span></div>
        <div class="admin-sidebar__label">Catalog</div>
        <a href="${pageContext.request.contextPath}/admin/products" class="admin-nav__item active">
            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg>
            Products
        </a>
        <div class="admin-sidebar__label">Orders</div>
        <a href="${pageContext.request.contextPath}/admin/orders" class="admin-nav__item">
            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M6 2L3 6v14a2 2 0 002 2h14a2 2 0 002-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 01-8 0"/></svg>
            Orders
        </a>
        <div style="margin-top:auto;padding:20px;">
            <a href="${pageContext.request.contextPath}/" style="font-size:13px;color:rgba(255,255,255,0.4);">← View Store</a>
        </div>
    </aside>

    <!-- Main Content -->
    <div class="admin-content">
        <div class="admin-header">
            <div class="admin-header__title">Product Catalog</div>
            <a href="${pageContext.request.contextPath}/admin/product/new" class="btn btn--primary btn--sm">+ New Product</a>
        </div>
        <div class="admin-body">
            <div class="admin-table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Product</th>
                            <th>Brand</th>
                            <th>Category</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="p" items="${products}">
                            <tr>
                                <td>
                                    <div style="display:flex;align-items:center;gap:12px;">
                                        <c:choose>
                                            <c:when test="${not empty p.thumbnailUrl}">
                                                <img class="table-thumb" src="${pageContext.request.contextPath}${p.thumbnailUrl}" alt="${p.name}">
                                            </c:when>
                                            <c:otherwise>
                                                <div class="table-thumb" style="background:var(--surface);display:flex;align-items:center;justify-content:center;font-size:10px;color:var(--text-muted);">No Img</div>
                                            </c:otherwise>
                                        </c:choose>
                                        <div>
                                            <div style="font-weight:600;font-size:14px;">${p.name}</div>
                                            <div style="font-size:12px;color:var(--text-muted);">${p.slug}</div>
                                        </div>
                                    </div>
                                </td>
                                <td>${p.brand}</td>
                                <td>${p.category.name}</td>
                                <td><span class="badge ${p.active ? 'badge--active' : 'badge--inactive'}">${p.active ? 'Active' : 'Inactive'}</span></td>
                                <td>
                                    <div class="action-group">
                                        <a href="${pageContext.request.contextPath}/admin/product/edit?id=${p.id}" class="btn btn--ghost btn--sm">Edit</a>
                                        <a href="${pageContext.request.contextPath}/admin/product-variants?productId=${p.id}" class="btn btn--ghost btn--sm">Variants</a>
                                        <a href="${pageContext.request.contextPath}/admin/product-gallery?productId=${p.id}" class="btn btn--ghost btn--sm">Gallery</a>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty products}">
                            <tr><td colspan="5" style="text-align:center;padding:48px;color:var(--text-muted);">No products yet. <a href="${pageContext.request.contextPath}/admin/product/new" style="color:var(--black);font-weight:600;">Create your first →</a></td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
