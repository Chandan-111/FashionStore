<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="My Wishlist — FashionStore" scope="request"/>
<c:set var="extraCss" value="product.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<div style="border-bottom:1px solid var(--surface-hi);padding:28px 0;background:white;">
    <div class="container">
        <h1 style="font-size:28px;">My Wishlist</h1>
        <p style="font-size:14px;color:var(--text-muted);margin-top:4px;">Items you've saved for later</p>
    </div>
</div>

<div class="container" style="padding-top:40px;padding-bottom:80px;">
    <c:choose>
        <c:when test="${empty wishlistProducts}">
            <div class="empty-state">
                <div class="empty-state__icon">♡</div>
                <div class="empty-state__title">Your wishlist is empty</div>
                <p class="empty-state__text">Save items you love by tapping the heart icon on any product.</p>
                <a href="${pageContext.request.contextPath}/shop" class="btn btn--primary btn--lg">Explore Collection</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="product-grid">
                <c:forEach var="p" items="${wishlistProducts}">
                    <div class="product-card">
                        <a href="${pageContext.request.contextPath}/product?slug=${p.slug}">
                            <div class="product-card__img-wrap">
                                <img class="product-card__img"
                                     src="${not empty p.thumbnailUrl ? pageContext.request.contextPath.concat(p.thumbnailUrl) : 'https://placehold.co/400x533/f1edec/747878?text=No+Image'}"
                                     alt="${p.name}" loading="lazy">
                            </div>
                        </a>
                        <div class="product-card__body">
                            <div class="product-card__meta">${p.brand} &middot; ${p.category.name}</div>
                            <a href="${pageContext.request.contextPath}/product?slug=${p.slug}">
                                <div class="product-card__name">${p.name}</div>
                            </a>
                            <div class="product-card__price" style="margin-bottom:12px;">
                                <c:choose>
                                    <c:when test="${p.minPrice > 0}">
                                        <span class="price-from">Starting from</span>
                                        <fmt:formatNumber value="${p.minPrice}" type="currency" currencySymbol="₹"/>
                                    </c:when>
                                    <c:otherwise><span style="color:var(--text-muted);font-size:13px;">Currently unavailable</span></c:otherwise>
                                </c:choose>
                            </div>
                            <div style="display:flex;gap:8px;">
                                <a href="${pageContext.request.contextPath}/product?slug=${p.slug}" class="btn btn--primary btn--sm" style="flex:1;">View Item</a>
                                <form action="${pageContext.request.contextPath}/user/wishlist" method="POST">
                                    <input type="hidden" name="action" value="remove">
                                    <input type="hidden" name="productId" value="${p.id}">
                                    <button type="submit" class="btn btn--ghost btn--sm" title="Remove">
                                        <svg width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
