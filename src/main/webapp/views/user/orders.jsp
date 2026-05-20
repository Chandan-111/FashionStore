<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="My Orders — FashionStore" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<div style="border-bottom:1px solid var(--surface-hi);padding:28px 0;background:white;">
    <div class="container"><h1 style="font-size:28px;">My Orders</h1></div>
</div>

<div class="container" style="padding:40px 0 80px;">
    <c:choose>
        <c:when test="${empty orders}">
            <div class="empty-state">
                <div class="empty-state__icon">📦</div>
                <div class="empty-state__title">No orders yet</div>
                <p class="empty-state__text">Once you place an order, it will appear here.</p>
                <a href="${pageContext.request.contextPath}/shop" class="btn btn--primary btn--lg">Start Shopping</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="admin-table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Order Number</th>
                            <th>Date</th>
                            <th>Status</th>
                            <th>Total</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="order" items="${orders}">
                            <tr>
                                <td><strong style="font-family:var(--font-heading);">${order.orderNumber}</strong></td>
                                <td><fmt:formatDate value="${order.createdAt}" pattern="MMM d, yyyy"/></td>
                                <td>
                                    <span class="badge badge--${order.status.toLowerCase()}">${order.status}</span>
                                </td>
                                <td><fmt:formatNumber value="${order.totalAmount}" type="currency" currencySymbol="₹"/></td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/order-details?id=${order.id}" class="btn btn--ghost btn--sm">View Details</a>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
