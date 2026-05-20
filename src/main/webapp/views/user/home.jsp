<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="FashionStore — Premium Fashion" scope="request"/>
<c:set var="extraCss" value="home.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<!-- HERO -->
<section style="background:var(--black);color:white;padding:120px 0;text-align:center;position:relative;overflow:hidden;">
    <div style="position:absolute;inset:0;background:linear-gradient(135deg,#1a1a1a 0%,#2d2d2d 100%);opacity:0.9;"></div>
    <div class="container" style="position:relative;z-index:1;">
        <p style="font-size:11px;letter-spacing:0.2em;text-transform:uppercase;opacity:0.5;margin-bottom:20px;">New Collection 2025</p>
        <h1 style="color:white;font-size:clamp(40px,7vw,80px);font-weight:700;letter-spacing:-0.03em;line-height:1.05;margin-bottom:24px;">
            Dress With<br>Intention.
        </h1>
        <p style="opacity:0.65;font-size:18px;margin-bottom:40px;max-width:480px;margin-left:auto;margin-right:auto;line-height:1.6;">
            Curated premium fashion for the discerning individual.
        </p>
        <div style="display:flex;gap:16px;justify-content:center;flex-wrap:wrap;">
            <a href="${pageContext.request.contextPath}/shop" class="btn btn--primary btn--lg" style="background:white;color:black;border-color:white;">Shop Now</a>
            <a href="${pageContext.request.contextPath}/shop?sort=newest" class="btn btn--ghost btn--lg" style="color:white;border-color:rgba(255,255,255,0.35);">New Arrivals</a>
        </div>
    </div>
</section>

<!-- FEATURED PRODUCTS -->
<section class="section">
    <div class="container">
        <div style="text-align:center;margin-bottom:48px;">
            <p class="label" style="margin-bottom:8px;">Curated Selection</p>
            <h2>Trending Now</h2>
        </div>

        <div class="product-grid">
            <c:forEach var="p" items="${featuredProducts}" varStatus="status">
                <c:if test="${status.index < 8}">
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
                            <div class="product-card__price">
                                <c:if test="${p.minPrice > 0}">
                                    <span class="price-from">Starting from</span>
                                    <fmt:formatNumber value="${p.minPrice}" type="currency" currencySymbol="₹"/>
                                </c:if>
                                <c:if test="${p.minPrice <= 0}"><span style="color:var(--text-muted);font-size:13px;">Currently unavailable</span></c:if>
                            </div>
                        </div>
                        <!-- Wishlist Btn -->
                        <c:if test="${not empty sessionScope.loggedInUser}">
                            <button class="product-card__wishlist" data-wishlist-btn data-product-id="${p.id}" data-active="false" title="Add to wishlist" aria-label="Add to wishlist">
                                <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                            </button>
                        </c:if>
                    </div>
                </c:if>
            </c:forEach>
        </div>

        <c:if test="${empty featuredProducts}">
            <div class="empty-state">
                <div class="empty-state__icon">🛍</div>
                <div class="empty-state__title">Products Coming Soon</div>
                <p class="empty-state__text">Our catalog is being curated. Check back shortly.</p>
            </div>
        </c:if>

        <div style="text-align:center;margin-top:48px;">
            <a href="${pageContext.request.contextPath}/shop" class="btn btn--outline btn--lg">View All Products</a>
        </div>
    </div>
</section>

<!-- EDITORIAL STRIP -->
<section style="background:var(--black);color:white;padding:80px 0;margin:0;">
    <div class="container" style="text-align:center;">
        <p class="label" style="color:rgba(255,255,255,0.4);margin-bottom:16px;">The FashionStore Promise</p>
        <h2 style="color:white;margin-bottom:40px;">Quality Over Quantity</h2>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:48px;max-width:900px;margin:0 auto;">
            <div>
                <div style="font-size:28px;margin-bottom:12px;">✦</div>
                <div style="font-weight:600;margin-bottom:8px;font-family:var(--font-heading);">Free Returns</div>
                <p style="opacity:0.55;font-size:14px;">30-day hassle-free returns on all orders.</p>
            </div>
            <div>
                <div style="font-size:28px;margin-bottom:12px;">✦</div>
                <div style="font-weight:600;margin-bottom:8px;font-family:var(--font-heading);">Premium Quality</div>
                <p style="opacity:0.55;font-size:14px;">Every piece is quality-checked before dispatch.</p>
            </div>
            <div>
                <div style="font-size:28px;margin-bottom:12px;">✦</div>
                <div style="font-weight:600;margin-bottom:8px;font-family:var(--font-heading);">Secure Checkout</div>
                <p style="opacity:0.55;font-size:14px;">Your data is always safe with us.</p>
            </div>
        </div>
    </div>
</section>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
