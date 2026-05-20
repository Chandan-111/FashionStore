<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Shop — FashionStore" scope="request"/>
<c:set var="extraCss" value="home.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<!-- Page Header -->
<div style="border-bottom:1px solid var(--surface-hi);padding:28px 0;background:white;">
    <div class="container" style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:12px;">
        <div>
            <h1 style="font-size:28px;margin-bottom:4px;">Shop</h1>
            <p style="font-size:14px;color:var(--text-muted);">${totalProducts} products found</p>
        </div>
        <!-- Mobile filter button -->
        <button class="btn btn--outline btn--sm mobile-filter-btn">
            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><line x1="4" y1="6" x2="20" y2="6"/><line x1="8" y1="12" x2="16" y2="12"/><line x1="11" y1="18" x2="13" y2="18"/></svg>
            Filters
        </button>
    </div>
</div>

<div class="container">
    <div class="shop-layout">
        <!-- SIDEBAR FILTERS -->
        <aside class="filter-sidebar">
            <div class="filter-sidebar__header">
                <span class="filter-sidebar__title">Filters</span>
                <c:if test="${not empty q or not empty selectedCategoryId or not empty selectedSizeId or not empty selectedColorId}">
                    <a href="${pageContext.request.contextPath}/shop" class="filter-clear">Clear All</a>
                </c:if>
            </div>

            <form action="${pageContext.request.contextPath}/shop" method="GET" id="filter-form">
                <!-- Search -->
                <div class="filter-section">
                    <div class="filter-section__label">Search</div>
                    <input class="filter-input" type="text" name="q" value="${q}" placeholder="Keywords..." autocomplete="off">
                </div>

                <!-- Category -->
                <div class="filter-section">
                    <div class="filter-section__label">Category</div>
                    <div class="filter-options">
                        <label class="filter-option">
                            <input type="radio" name="category" value="" ${empty selectedCategoryId ? 'checked' : ''} onchange="this.form.submit()">
                            <span class="filter-option__label">All Categories</span>
                        </label>
                        <c:forEach var="cat" items="${categories}">
                            <label class="filter-option">
                                <input type="radio" name="category" value="${cat.id}" ${selectedCategoryId == cat.id ? 'checked' : ''} onchange="this.form.submit()">
                                <span class="filter-option__label">${cat.name}</span>
                            </label>
                        </c:forEach>
                    </div>
                </div>

                <!-- Size -->
                <div class="filter-section">
                    <div class="filter-section__label">Size</div>
                    <div class="size-chips">
                        <c:forEach var="sz" items="${sizes}">
                            <button type="submit" name="size" value="${sz.id}"
                                class="size-chip ${selectedSizeId == sz.id ? 'selected' : ''}"
                                style="<c:if test='${selectedSizeId == sz.id}'>background:var(--black);color:white;border-color:var(--black);</c:if>">
                                ${sz.name}
                            </button>
                        </c:forEach>
                    </div>
                </div>

                <!-- Sort -->
                <div class="filter-section">
                    <div class="filter-section__label">Sort By</div>
                    <select name="sort" class="filter-input" onchange="this.form.submit()">
                        <option value="newest" ${selectedSort == 'newest' or empty selectedSort ? 'selected' : ''}>Newest</option>
                        <option value="priceAsc"  ${selectedSort == 'priceAsc'  ? 'selected' : ''}>Price: Low → High</option>
                        <option value="priceDesc" ${selectedSort == 'priceDesc' ? 'selected' : ''}>Price: High → Low</option>
                    </select>
                </div>

                <button type="submit" class="btn btn--primary btn--full" style="margin-top:8px;">Apply</button>
            </form>
        </aside>

        <!-- MAIN GRID -->
        <main>
            <!-- Active Filter Chips -->
            <c:if test="${not empty q or not empty selectedCategoryId or not empty selectedSizeId}">
                <div class="active-filters-bar">
                    <span class="active-filters-bar__label">Active:</span>
                    <c:if test="${not empty q}">
                        <span class="filter-chip">"${q}" <a href="${pageContext.request.contextPath}/shop?category=${selectedCategoryId}&size=${selectedSizeId}&sort=${selectedSort}" class="filter-chip__remove">✕</a></span>
                    </c:if>
                </div>
            </c:if>

            <!-- Product Grid -->
            <div class="product-grid">
                <c:forEach var="p" items="${products}">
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
                                <c:choose>
                                    <c:when test="${p.minPrice > 0}">
                                        <span class="price-from">Starting from</span>
                                        <fmt:formatNumber value="${p.minPrice}" type="currency" currencySymbol="₹"/>
                                    </c:when>
                                    <c:otherwise><span style="color:var(--text-muted);font-size:13px;">Unavailable</span></c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        <c:if test="${not empty sessionScope.loggedInUser}">
                            <button class="product-card__wishlist" data-wishlist-btn data-product-id="${p.id}" data-active="false" title="Wishlist" aria-label="Add to wishlist">
                                <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                            </button>
                        </c:if>
                    </div>
                </c:forEach>
            </div>

            <!-- Empty State -->
            <c:if test="${empty products}">
                <div class="empty-state">
                    <div class="empty-state__icon">🔍</div>
                    <div class="empty-state__title">No Products Found</div>
                    <p class="empty-state__text">Try adjusting your search or removing some filters.</p>
                    <a href="${pageContext.request.contextPath}/shop" class="btn btn--outline">Clear Filters</a>
                </div>
            </c:if>

            <!-- Pagination -->
            <c:if test="${totalPages > 1}">
                <div class="pagination">
                    <c:if test="${currentPage > 1}">
                        <a href="${pageContext.request.contextPath}/shop?q=${q}&category=${selectedCategoryId}&size=${selectedSizeId}&sort=${selectedSort}&page=${currentPage-1}" class="pagination__btn">←</a>
                    </c:if>
                    <c:forEach begin="1" end="${totalPages}" var="pg">
                        <a href="${pageContext.request.contextPath}/shop?q=${q}&category=${selectedCategoryId}&size=${selectedSizeId}&sort=${selectedSort}&page=${pg}"
                           class="pagination__btn ${pg == currentPage ? 'active' : ''}">${pg}</a>
                    </c:forEach>
                    <c:if test="${currentPage < totalPages}">
                        <a href="${pageContext.request.contextPath}/shop?q=${q}&category=${selectedCategoryId}&size=${selectedSizeId}&sort=${selectedSort}&page=${currentPage+1}" class="pagination__btn">→</a>
                    </c:if>
                </div>
            </c:if>
        </main>
    </div>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
