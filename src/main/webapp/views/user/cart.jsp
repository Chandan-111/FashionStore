<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Your Cart — FashionStore" scope="request"/>
<c:set var="extraCss" value="product.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<div style="border-bottom:1px solid var(--surface-hi);padding:28px 0;background:white;">
    <div class="container"><h1 style="font-size:28px;">Shopping Cart</h1></div>
</div>

<div class="container">
    <div class="cart-layout">

        <!-- Cart Items -->
        <div>
            <c:choose>
                <c:when test="${empty cartItems}">
                    <div class="empty-state" style="padding:80px 0;">
                        <div class="empty-state__icon">🛒</div>
                        <div class="empty-state__title">Your cart is empty</div>
                        <p class="empty-state__text">Looks like you haven't added anything yet. Explore our collection.</p>
                        <a href="${pageContext.request.contextPath}/shop" class="btn btn--primary btn--lg">Start Shopping</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <p class="label" style="padding-bottom:16px;border-bottom:1px solid var(--surface-hi);">${cartItems.size()} Item<c:if test="${cartItems.size() != 1}">s</c:if></p>

                    <c:forEach var="item" items="${cartItems}">
                        <div class="cart-item">
                            <div class="cart-item__img">
                                <img src="${not empty item.productVariant.product.thumbnailUrl ? pageContext.request.contextPath.concat(item.productVariant.product.thumbnailUrl) : 'https://placehold.co/100x130/f1edec/747878'}"
                                     alt="${item.productVariant.product.name}">
                            </div>
                            <div>
                                <div class="cart-item__brand">${item.productVariant.product.brand}</div>
                                <div class="cart-item__name">${item.productVariant.product.name}</div>
                                <div class="cart-item__meta">Size: ${item.productVariant.size.name} &nbsp;·&nbsp; Color: ${item.productVariant.color.name}</div>
                                <div class="cart-item__price"><fmt:formatNumber value="${item.productVariant.price}" type="currency" currencySymbol="₹"/></div>
                                <div class="cart-item__actions">
                                    <form action="${pageContext.request.contextPath}/cart?action=update" method="POST" style="display:flex;align-items:center;gap:8px;">
                                        <input type="hidden" name="cartId" value="${item.id}">
                                        <div class="quantity-selector" style="transform:scale(0.9);transform-origin:left;">
                                            <button type="button" class="quantity-selector__btn quantity-selector__btn--dec">−</button>
                                            <input type="number" name="quantity" class="quantity-selector__val" value="${item.quantity}" min="1" max="${item.productVariant.stock}">
                                            <button type="button" class="quantity-selector__btn quantity-selector__btn--inc">+</button>
                                        </div>
                                        <button type="submit" class="btn btn--ghost btn--sm">Update</button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/cart?action=remove" method="POST">
                                        <input type="hidden" name="cartId" value="${item.id}">
                                        <button type="submit" class="cart-item__remove">Remove</button>
                                    </form>
                                </div>
                            </div>
                            <div class="cart-item__total">
                                <fmt:formatNumber value="${item.getItemTotal()}" type="currency" currencySymbol="₹"/>
                            </div>
                        </div>
                    </c:forEach>

                    <div style="padding:20px 0;">
                        <a href="${pageContext.request.contextPath}/shop" class="btn btn--ghost btn--sm">← Continue Shopping</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Order Summary -->
        <c:if test="${not empty cartItems}">
            <div>
                <div class="order-summary-card">
                    <div class="order-summary-card__title">Order Summary</div>
                    <div class="order-summary-row">
                        <span>Subtotal (${cartItems.size()} items)</span>
                        <span><fmt:formatNumber value="${grandTotal}" type="currency" currencySymbol="₹"/></span>
                    </div>
                    <div class="order-summary-row">
                        <span>Shipping</span>
                        <span style="color:var(--accent);font-weight:500;">Free</span>
                    </div>
                    <div class="order-summary-row order-summary-row--total">
                        <span>Total</span>
                        <span><fmt:formatNumber value="${grandTotal}" type="currency" currencySymbol="₹"/></span>
                    </div>

                    <a href="${pageContext.request.contextPath}/checkout" class="btn btn--primary btn--full btn--lg" style="margin-top:24px;">
                        Proceed to Checkout
                    </a>

                    <!-- Trust Indicators -->
                    <div class="trust-indicators">
                        <div class="trust-item">
                            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                            Secure SSL checkout
                        </div>
                        <div class="trust-item">
                            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>
                            Free delivery on all orders
                        </div>
                        <div class="trust-item">
                            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 1 0 .49-3.5"/></svg>
                            30-day easy returns
                        </div>
                    </div>
                </div>
            </div>
        </c:if>
    </div>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
