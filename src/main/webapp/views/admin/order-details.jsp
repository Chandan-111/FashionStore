<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Order ${order.orderNumber} — Admin" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">

<div class="admin-layout">
    <aside class="admin-sidebar">
        <div class="admin-sidebar__logo">FASHIONSTORE<br><span style="font-size:10px;opacity:0.4;font-weight:400;letter-spacing:0.1em;">ADMIN</span></div>
        <a href="${pageContext.request.contextPath}/admin/products" class="admin-nav__item">Products</a>
        <a href="${pageContext.request.contextPath}/admin/orders" class="admin-nav__item active">Orders</a>
    </aside>

    <div class="admin-content">
        <div class="admin-header">
            <div>
                <div class="admin-header__title">Order: ${order.orderNumber}</div>
                <a href="${pageContext.request.contextPath}/admin/orders" style="font-size:13px;color:var(--text-muted);">← Back to orders</a>
            </div>
            <span class="badge badge--${order.status.toLowerCase()}" style="font-size:13px;padding:6px 14px;">${order.status}</span>
        </div>

        <div class="admin-body">
            <div style="display:grid;grid-template-columns:1fr 340px;gap:28px;align-items:start;">

                <!-- Left Column -->
                <div>
                    <!-- Customer -->
                    <div class="form-section">
                        <div class="form-section__title">Customer Information</div>
                        <p style="margin-bottom:4px;"><strong>Email:</strong> ${order.user.email}</p>
                        <p><strong>Placed:</strong> <fmt:formatDate value="${order.createdAt}" pattern="MMM d, yyyy 'at' HH:mm"/></p>
                    </div>

                    <!-- Shipping -->
                    <div class="form-section">
                        <div class="form-section__title">Shipping Address</div>
                        <p style="white-space:pre-wrap;font-size:14px;line-height:1.7;">${order.shippingAddress}</p>
                    </div>

                    <!-- Items -->
                    <div class="form-section">
                        <div class="form-section__title">Order Items</div>
                        <table class="data-table" style="border:none;">
                            <thead>
                                <tr>
                                    <th>Product</th>
                                    <th>Variant</th>
                                    <th>Price</th>
                                    <th>Qty</th>
                                    <th>Subtotal</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="item" items="${order.orderItems}">
                                    <tr>
                                        <td style="font-weight:500;">${item.productName}</td>
                                        <td style="color:var(--text-muted);font-size:13px;">${item.sizeName} · ${item.colorName}</td>
                                        <td><fmt:formatNumber value="${item.priceAtPurchase}" type="currency" currencySymbol="₹"/></td>
                                        <td>${item.quantity}</td>
                                        <td><fmt:formatNumber value="${item.priceAtPurchase * item.quantity}" type="currency" currencySymbol="₹"/></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                        <div style="padding:16px 16px 0;text-align:right;border-top:1px solid var(--surface-hi);margin-top:8px;">
                            <strong>Grand Total: <fmt:formatNumber value="${order.totalAmount}" type="currency" currencySymbol="₹"/></strong>
                        </div>
                    </div>

                    <!-- Status History Timeline -->
                    <div class="form-section">
                        <div class="form-section__title">Status History</div>
                        <div class="status-timeline">
                            <c:forEach var="h" items="${statusHistory}">
                                <div class="timeline-item">
                                    <div class="timeline-dot">✓</div>
                                    <div class="timeline-content">
                                        <div class="timeline-status">${h.status}</div>
                                        <div class="timeline-meta">
                                            <fmt:formatDate value="${h.createdAt}" pattern="MMM d, yyyy HH:mm"/> ·
                                            ${h.changedBy != null ? h.changedBy.email : 'System'}
                                        </div>
                                        <c:if test="${not empty h.notes}">
                                            <div class="timeline-note">"${h.notes}"</div>
                                        </c:if>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </div>

                <!-- Right Column: Update Status -->
                <div>
                    <div class="form-section" style="position:sticky;top:calc(var(--nav-height)+24px);">
                        <div class="form-section__title">Update Status</div>
                        <c:choose>
                            <c:when test="${order.status == 'DELIVERED' || order.status == 'CANCELLED'}">
                                <div style="padding:16px;background:var(--surface);border-radius:var(--radius-sm);font-size:14px;color:var(--text-muted);">
                                    This order has reached a terminal state and cannot be modified.
                                </div>
                            </c:when>
                            <c:otherwise>
                                <form action="${pageContext.request.contextPath}/admin/update-order-status" method="POST" style="display:flex;flex-direction:column;gap:16px;">
                                    <input type="hidden" name="orderId" value="${order.id}">
                                    <div class="input-group">
                                        <label class="input-label">New Status</label>
                                        <select name="newStatus" class="input">
                                            <c:if test="${order.status == 'PLACED'}">
                                                <option value="SHIPPED">SHIPPED</option>
                                                <option value="CANCELLED">CANCELLED</option>
                                            </c:if>
                                            <c:if test="${order.status == 'SHIPPED'}">
                                                <option value="DELIVERED">DELIVERED</option>
                                            </c:if>
                                        </select>
                                    </div>
                                    <div class="input-group">
                                        <label class="input-label">Admin Notes (Tracking #, reason, etc.)</label>
                                        <textarea name="notes" class="input" rows="3" required style="resize:vertical;"></textarea>
                                    </div>
                                    <button type="submit" class="btn btn--primary btn--full">Submit Update</button>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
