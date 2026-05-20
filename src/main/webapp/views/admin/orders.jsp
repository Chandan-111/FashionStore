<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Orders — Admin" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">

<div class="admin-layout">
    <aside class="admin-sidebar">
        <div class="admin-sidebar__logo">FASHIONSTORE<br><span style="font-size:10px;opacity:0.4;font-weight:400;letter-spacing:0.1em;">ADMIN</span></div>
        <div class="admin-sidebar__label">Catalog</div>
        <a href="${pageContext.request.contextPath}/admin/products" class="admin-nav__item">Products</a>
        <div class="admin-sidebar__label">Orders</div>
        <a href="${pageContext.request.contextPath}/admin/orders" class="admin-nav__item active">Orders</a>
    </aside>

    <div class="admin-content">
        <div class="admin-header">
            <div class="admin-header__title">Order Management</div>
        </div>
        <div class="admin-body">
            <div class="admin-table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Order #</th>
                            <th>Customer</th>
                            <th>Status</th>
                            <th>Date</th>
                            <th>Total</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="order" items="${orders}">
                            <tr>
                                <td><strong style="font-family:var(--font-heading);font-size:13px;">${order.orderNumber}</strong></td>
                                <td>${order.user.fullName}</td>
                                <td><span class="badge badge--${order.status.toLowerCase()}">${order.status}</span></td>
                                <td><fmt:formatDate value="${order.createdAt}" pattern="MMM d, yyyy"/></td>
                                <td><fmt:formatNumber value="${order.totalAmount}" type="currency" currencySymbol="₹"/></td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/admin/order-details?id=${order.id}" class="btn btn--ghost btn--sm">View</a>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty orders}">
                            <tr><td colspan="6" style="text-align:center;padding:48px;color:var(--text-muted);">No orders placed yet.</td></tr>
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
