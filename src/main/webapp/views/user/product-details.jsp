<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="${product.name} — FashionStore" scope="request"/>
<c:set var="extraCss" value="product.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<div class="container">
    <div class="product-detail-layout">

        <!-- LEFT: Gallery -->
        <div>
            <div class="product-gallery__main">
                <img id="main-product-img"
                     src="${not empty product.thumbnailUrl ? pageContext.request.contextPath.concat(product.thumbnailUrl) : 'https://placehold.co/600x750/f1edec/747878?text=No+Image'}"
                     alt="${product.name}">
            </div>
            <c:if test="${not empty product.images}">
                <div class="product-gallery__thumbs">
                    <!-- Thumbnail: main image first -->
                    <div class="product-gallery__thumb active" data-src="${pageContext.request.contextPath}${product.thumbnailUrl}">
                        <img src="${pageContext.request.contextPath}${product.thumbnailUrl}" alt="Main">
                    </div>
                    <c:forEach var="img" items="${product.images}">
                        <div class="product-gallery__thumb" data-src="${pageContext.request.contextPath}${img.imageUrl}">
                            <img src="${pageContext.request.contextPath}${img.imageUrl}" alt="Gallery image" loading="lazy">
                        </div>
                    </c:forEach>
                </div>
            </c:if>
        </div>

        <!-- RIGHT: Product Info -->
        <div>
            <p class="product-info__brand">${product.brand}</p>
            <h1 class="product-info__name">${product.name}</h1>
            <p class="product-info__category">${product.category.name}</p>

            <div class="product-info__price" id="variant-price">
                <c:choose>
                    <c:when test="${not empty variants}">Select a variant</c:when>
                    <c:otherwise>—</c:otherwise>
                </c:choose>
            </div>

            <p id="variant-sku" style="font-size:12px;color:var(--text-muted);margin-bottom:20px;"></p>

            <hr class="product-info__divider">

            <!-- Size Selection -->
            <c:if test="${not empty sizes}">
                <div class="variant-section">
                    <div class="variant-section__label">Size</div>
                    <div class="size-options">
                        <c:forEach var="sz" items="${sizes}">
                            <button type="button" class="size-option" data-size-id="${sz.id}">${sz.name}</button>
                        </c:forEach>
                    </div>
                </div>
            </c:if>

            <!-- Color Selection -->
            <c:if test="${not empty colors}">
                <div class="variant-section" style="margin-top:16px;">
                    <div class="variant-section__label">Color</div>
                    <div class="color-options">
                        <c:forEach var="col" items="${colors}">
                            <div class="color-option" data-color-id="${col.id}" title="${col.name}" style="background:${col.hexCode};"></div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>

            <!-- Variant Table (hidden — used by JS) -->
            <script>
                const variantData = [
                    <c:forEach var="v" items="${variants}" varStatus="vs">
                    { id: ${v.id}, sizeId: ${v.size.id}, colorId: ${v.color.id}, price: ${v.price}, stock: ${v.stock}, sku: '${v.sku}' }<c:if test="${!vs.last}">,</c:if>
                    </c:forEach>
                ];
                function findVariant(sizeId, colorId) {
                    return variantData.find(v => v.sizeId === sizeId && v.colorId === colorId) || null;
                }
                let selectedSizeId = null, selectedColorId = null;
                document.addEventListener('DOMContentLoaded', () => {
                    function trySelectVariant() {
                        if (!selectedSizeId || !selectedColorId) return;
                        const v = findVariant(selectedSizeId, selectedColorId);
                        const priceEl = document.getElementById('variant-price');
                        const skuEl = document.getElementById('variant-sku');
                        const stockEl = document.getElementById('variant-stock');
                        const vidInput = document.getElementById('selected-variant-id');
                        const addBtn = document.getElementById('add-to-cart-btn');
                        if (v) {
                            priceEl.textContent = '₹' + v.price.toFixed(2);
                            skuEl.textContent = 'SKU: ' + v.sku;
                            if (vidInput) vidInput.value = v.id;
                            if (addBtn) addBtn.disabled = v.stock <= 0;
                            if (stockEl) {
                                if (v.stock <= 0) { stockEl.textContent = 'Out of stock'; stockEl.className = 'stock-info stock-info--low'; }
                                else if (v.stock <= 5) { stockEl.textContent = 'Only ' + v.stock + ' left!'; stockEl.className = 'stock-info stock-info--low'; }
                                else { stockEl.textContent = 'In stock'; stockEl.className = 'stock-info stock-info--in'; }
                            }
                        } else {
                            priceEl.textContent = 'Combination unavailable';
                            if (addBtn) addBtn.disabled = true;
                        }
                    }
                    document.querySelectorAll('.size-option').forEach(btn => {
                        btn.addEventListener('click', () => {
                            document.querySelectorAll('.size-option').forEach(b => b.classList.remove('selected'));
                            btn.classList.add('selected');
                            selectedSizeId = parseInt(btn.dataset.sizeId);
                            trySelectVariant();
                        });
                    });
                    document.querySelectorAll('.color-option').forEach(dot => {
                        dot.addEventListener('click', () => {
                            document.querySelectorAll('.color-option').forEach(d => d.classList.remove('selected'));
                            dot.classList.add('selected');
                            selectedColorId = parseInt(dot.dataset.colorId);
                            trySelectVariant();
                        });
                    });
                });
            </script>

            <hr class="product-info__divider">

            <!-- Stock Info -->
            <div class="stock-info" id="variant-stock">Select size and color to check availability</div>

            <!-- Quantity Selector -->
            <c:if test="${not empty sessionScope.loggedInUser}">
                <form action="${pageContext.request.contextPath}/cart?action=add" method="POST">
                    <input type="hidden" name="variantId" id="selected-variant-id" value="">
                    <div style="display:flex;align-items:center;gap:16px;margin-bottom:16px;">
                        <div class="quantity-selector">
                            <button type="button" class="quantity-selector__btn quantity-selector__btn--dec">−</button>
                            <input type="number" name="quantity" class="quantity-selector__val" value="1" min="1" max="99">
                            <button type="button" class="quantity-selector__btn quantity-selector__btn--inc">+</button>
                        </div>
                    </div>
                    <div class="product-cta">
                        <button type="submit" id="add-to-cart-btn" class="btn btn--primary btn--lg" disabled>Add to Cart</button>
                        <button type="button" class="btn btn--outline" data-wishlist-btn data-product-id="${product.id}" data-active="false" title="Wishlist" aria-label="Add to wishlist">
                            <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                        </button>
                    </div>
                </form>
            </c:if>
            <c:if test="${empty sessionScope.loggedInUser}">
                <a href="${pageContext.request.contextPath}/auth/login.jsp" class="btn btn--primary btn--full btn--lg">Login to Purchase</a>
            </c:if>

            <hr class="product-info__divider">

            <!-- Description -->
            <div>
                <p class="label" style="margin-bottom:12px;">About this product</p>
                <p style="font-size:15px;line-height:1.75;color:var(--text-secondary);">${product.description}</p>
            </div>
        </div>
    </div>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
