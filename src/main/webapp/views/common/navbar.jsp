<nav class="navbar">
    <div class="container">
        <div class="navbar__inner">
            <!-- Logo -->
            <a href="${pageContext.request.contextPath}/" class="navbar__logo">FASHIONSTORE</a>

            <!-- Desktop Nav -->
            <div class="navbar__nav">
                <a href="${pageContext.request.contextPath}/" class="navbar__link">Home</a>
                <a href="${pageContext.request.contextPath}/shop" class="navbar__link">Shop</a>
                <a href="${pageContext.request.contextPath}/shop?category=1" class="navbar__link">Men</a>
                <a href="${pageContext.request.contextPath}/shop?category=2" class="navbar__link">Women</a>
            </div>

            <!-- Actions -->
            <div class="navbar__actions">
                <!-- Wishlist -->
                <c:if test="${not empty sessionScope.loggedInUser}">
                    <a href="${pageContext.request.contextPath}/wishlist" class="navbar__icon-btn" title="Wishlist" aria-label="Wishlist">
                        <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                    </a>
                    <!-- Cart -->
                    <a href="${pageContext.request.contextPath}/cart" class="navbar__icon-btn" title="Cart" aria-label="Cart">
                        <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>
                        <c:if test="${not empty sessionScope.cartCount and sessionScope.cartCount > 0}">
                            <span class="navbar__badge">${sessionScope.cartCount}</span>
                        </c:if>
                    </a>
                    <!-- Profile -->
                    <a href="${pageContext.request.contextPath}/orders" class="navbar__icon-btn" title="My Orders" aria-label="My Orders">
                        <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                    </a>
                    <a href="${pageContext.request.contextPath}/auth/logout" class="btn btn--ghost btn--sm">Logout</a>
                </c:if>
                <c:if test="${empty sessionScope.loggedInUser}">
                    <a href="${pageContext.request.contextPath}/login" class="btn btn--outline btn--sm">Login</a>
                    <a href="${pageContext.request.contextPath}/register" class="btn btn--primary btn--sm">Register</a>
                </c:if>

                <!-- Mobile Toggle -->
                <button class="navbar__icon-btn navbar__mobile-toggle" aria-label="Menu">
                    <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>
                </button>
            </div>
        </div>
    </div>
</nav>

<!-- Mobile Drawer Overlay -->
<div class="mobile-drawer-overlay"></div>
<div class="mobile-drawer">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:24px;">
        <span style="font-family:var(--font-heading);font-size:18px;font-weight:700;">FASHIONSTORE</span>
        <button class="mobile-drawer__close navbar__icon-btn">
            <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
        </button>
    </div>
    <div style="display:flex;flex-direction:column;gap:4px;">
        <a href="${pageContext.request.contextPath}/" style="padding:14px 0;font-size:16px;font-weight:500;border-bottom:1px solid var(--surface-hi);color:var(--text-primary);">Home</a>
        <a href="${pageContext.request.contextPath}/shop" style="padding:14px 0;font-size:16px;font-weight:500;border-bottom:1px solid var(--surface-hi);color:var(--text-primary);">Shop</a>
        <c:if test="${not empty sessionScope.loggedInUser}">
            <a href="${pageContext.request.contextPath}/wishlist" style="padding:14px 0;font-size:16px;font-weight:500;border-bottom:1px solid var(--surface-hi);color:var(--text-primary);">Wishlist</a>
            <a href="${pageContext.request.contextPath}/cart" style="padding:14px 0;font-size:16px;font-weight:500;border-bottom:1px solid var(--surface-hi);color:var(--text-primary);">Cart</a>
            <a href="${pageContext.request.contextPath}/orders" style="padding:14px 0;font-size:16px;font-weight:500;border-bottom:1px solid var(--surface-hi);color:var(--text-primary);">My Orders</a>
            <a href="${pageContext.request.contextPath}/user/profile" style="padding:14px 0;font-size:16px;font-weight:500;border-bottom:1px solid var(--surface-hi);color:var(--text-primary);">Profile</a>
            <a href="${pageContext.request.contextPath}/auth/logout" style="margin-top:20px;" class="btn btn--outline btn--full">Logout</a>
        </c:if>
        <c:if test="${empty sessionScope.loggedInUser}">
            <a href="${pageContext.request.contextPath}/login" style="margin-top:20px;" class="btn btn--outline btn--full">Login</a>
            <a href="${pageContext.request.contextPath}/register" style="margin-top:10px;" class="btn btn--primary btn--full">Register</a>
        </c:if>
    </div>
</div>
