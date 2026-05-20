<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Order ${order.orderNumber} — FashionStore" scope="request"/>
<c:set var="extraCss" value="product.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
<%@ include file="/views/common/navbar.jsp" %>

<div style="border-bottom:1px solid var(--surface-hi);padding:28px 0;background:white;">
    <div class="container">
        <a href="${pageContext.request.contextPath}/orders" style="font-size:13px;color:var(--text-muted);margin-bottom:8px;display:inline-flex;align-items:center;gap:6px;">← My Orders</a>
        <h1 style="font-size:28px;margin-top:6px;">Order: ${order.orderNumber}</h1>
    </div>
</div>

<div class="container" style="padding:40px 0 80px;">
    <div style="display:grid;grid-template-columns:1fr 300px;gap:32px;align-items:start;">

        <!-- Items snapshot -->
        <div>
            <div class="form-section">
                <div class="form-section__title">
                    Items in this Order
                    <span class="badge badge--${order.status.toLowerCase()}" style="margin-left:12px;">${order.status}</span>
                </div>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Product</th>
                            <th>Variant</th>
                            <th>Price</th>
                            <th>Qty</th>
                            <th>Total</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="item" items="${order.orderItems}">
                            <tr>
                                <td style="font-weight:600;">${item.productName}</td>
                                <td style="color:var(--text-muted);font-size:13px;">${item.sizeName} · ${item.colorName}</td>
                                <td><fmt:formatNumber value="${item.priceAtPurchase}" type="currency" currencySymbol="₹"/></td>
                                <td>${item.quantity}</td>
                                <td><fmt:formatNumber value="${item.priceAtPurchase * item.quantity}" type="currency" currencySymbol="₹"/></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
                <div style="text-align:right;padding:16px 16px 0;border-top:1px solid var(--surface-hi);margin-top:8px;font-weight:700;font-size:17px;">
                    Total: <fmt:formatNumber value="${order.totalAmount}" type="currency" currencySymbol="₹"/>
                </div>
            </div>

            <!-- Status History -->
            <div class="form-section">
                <div class="form-section__title">Order Timeline</div>
                <div class="status-timeline">
                    <c:forEach var="h" items="${statusHistory}">
                        <div class="timeline-item">
                            <div class="timeline-dot">✓</div>
                            <div class="timeline-content">
                                <div class="timeline-status">${h.status}</div>
                                <div class="timeline-meta"><fmt:formatDate value="${h.createdAt}" pattern="MMM d, yyyy HH:mm"/></div>
                                <c:if test="${not empty h.notes}"><div class="timeline-note">"${h.notes}"</div></c:if>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>

        <!-- Sidebar -->
        <div>
            <div class="order-summary-card">
                <div class="order-summary-card__title">Order Summary</div>
                <div class="order-summary-row"><span>Status</span><span class="badge badge--${order.status.toLowerCase()}">${order.status}</span></div>
                <div class="order-summary-row"><span>Date Placed</span><span style="font-size:13px;"><fmt:formatDate value="${order.createdAt}" pattern="MMM d, yyyy"/></span></div>
                <div class="order-summary-row order-summary-row--total"><span>Total</span><fmt:formatNumber value="${order.totalAmount}" type="currency" currencySymbol="₹"/></div>
            </div>
            <div class="form-section" style="margin-top:16px;">
                <div class="form-section__title">Shipping Address</div>
                <p style="white-space:pre-wrap;font-size:14px;line-height:1.7;color:var(--text-secondary);">${order.shippingAddress}</p>
            </div>
            <a href="${pageContext.request.contextPath}/shop" class="btn btn--outline btn--full" style="margin-top:16px;">Continue Shopping</a>
        </div>
    </div>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
