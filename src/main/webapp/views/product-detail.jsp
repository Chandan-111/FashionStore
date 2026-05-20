<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="${product.name} — FashionStore" scope="request"/>
<c:set var="extraCss" value="home.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<style>
  .product-detail { display: grid; grid-template-columns: 1fr 1fr; gap: 60px; padding: 48px 0 80px; }
  .product-gallery__main { aspect-ratio: 3/4; border-radius: var(--radius-md); overflow: hidden; background: var(--surface); }
  .product-gallery__main img { width: 100%; height: 100%; object-fit: cover; }
  .product-gallery__thumbs { display: flex; gap: 10px; margin-top: 12px; flex-wrap: wrap; }
  .product-gallery__thumb { width: 72px; height: 90px; border-radius: var(--radius-sm); overflow: hidden; cursor: pointer; border: 2px solid transparent; background: var(--surface); transition: border-color var(--transition); }
  .product-gallery__thumb.active { border-color: var(--black); }
  .product-gallery__thumb img { width: 100%; height: 100%; object-fit: cover; }
  .product-info { display: flex; flex-direction: column; gap: 20px; }
  .product-info__brand { font-size: 12px; font-weight: 600; letter-spacing: 0.1em; text-transform: uppercase; color: var(--text-muted); }
  .product-info__name { font-family: var(--font-heading); font-size: 36px; font-weight: 700; line-height: 1.15; }
  .product-info__category { font-size: 13px; color: var(--text-muted); }
  .product-info__price { font-size: 28px; font-weight: 700; }
  .product-info__desc { font-size: 15px; color: var(--text-secondary); line-height: 1.7; }
  .variant-section__label { font-size: 12px; font-weight: 600; letter-spacing: 0.08em; text-transform: uppercase; color: var(--text-muted); margin-bottom: 10px; }
  .size-selector { display: flex; flex-wrap: wrap; gap: 8px; }
  .size-btn { padding: 10px 18px; border: 1.5px solid var(--outline); border-radius: var(--radius-sm); font-size: 14px; font-weight: 500; cursor: pointer; background: white; transition: all var(--transition); }
  .size-btn:hover { border-color: var(--black); }
  .size-btn.selected { background: var(--black); color: white; border-color: var(--black); }
  .size-btn:disabled { opacity: 0.35; cursor: not-allowed; }
  .color-selector { display: flex; gap: 10px; flex-wrap: wrap; }
  .color-swatch { width: 32px; height: 32px; border-radius: 50%; border: 2px solid transparent; cursor: pointer; transition: all var(--transition); outline: none; }
  .color-swatch.selected { border-color: var(--black); box-shadow: 0 0 0 2px white, 0 0 0 4px var(--black); }
  .add-to-cart-btn { padding: 18px 32px; font-size: 15px; font-weight: 600; border-radius: var(--radius-sm); background: var(--black); color: white; border: none; cursor: pointer; width: 100%; transition: opacity var(--transition); letter-spacing: 0.04em; }
  .add-to-cart-btn:hover { opacity: 0.82; }
  .add-to-cart-btn:disabled { opacity: 0.4; cursor: not-allowed; }
  .stock-badge { display: inline-block; font-size: 12px; padding: 4px 10px; border-radius: 20px; font-weight: 600; }
  .stock-badge--in { background: #e8f5e9; color: #2e7d32; }
  .stock-badge--low { background: #fff8e1; color: #e65100; }
  .stock-badge--out { background: #fce4ec; color: #c62828; }
  .divider { border: none; border-top: 1px solid var(--surface-hi); margin: 4px 0; }
  @media (max-width: 768px) {
    .product-detail { grid-template-columns: 1fr; gap: 32px; }
    .product-info__name { font-size: 26px; }
  }
</style>

<div class="container">
  <div class="product-detail">

    <%-- ── Gallery column ──────────────────────────────────────────────────── --%>
    <div class="product-gallery">
      <div class="product-gallery__main">
        <c:choose>
          <c:when test="${not empty product.thumbnailUrl}">
            <img id="main-img"
                 src="${pageContext.request.contextPath}${product.thumbnailUrl}"
                 alt="${product.name}">
          </c:when>
          <c:otherwise>
            <img id="main-img"
                 src="https://placehold.co/600x800/f1edec/747878?text=No+Image"
                 alt="${product.name}">
          </c:otherwise>
        </c:choose>
      </div>

      <%-- Thumbnails from gallery images if available --%>
      <c:if test="${not empty product.images}">
        <div class="product-gallery__thumbs">
          <c:if test="${not empty product.thumbnailUrl}">
            <div class="product-gallery__thumb active"
                 onclick="setMain('${pageContext.request.contextPath}${product.thumbnailUrl}', this)">
              <img src="${pageContext.request.contextPath}${product.thumbnailUrl}" alt="thumb">
            </div>
          </c:if>
          <c:forEach var="img" items="${product.images}">
            <div class="product-gallery__thumb"
                 onclick="setMain('${pageContext.request.contextPath}${img.imageUrl}', this)">
              <img src="${pageContext.request.contextPath}${img.imageUrl}" alt="gallery">
            </div>
          </c:forEach>
        </div>
      </c:if>
    </div>

    <%-- ── Info column ──────────────────────────────────────────────────────── --%>
    <div class="product-info">
      <div>
        <div class="product-info__brand">${product.brand}</div>
        <h1 class="product-info__name">${product.name}</h1>
        <div class="product-info__category">${product.category.name}</div>
      </div>

      <%-- Price — driven by selected variant via JS, defaults to min price --%>
      <div class="product-info__price" id="variant-price">
        <c:choose>
          <c:when test="${not empty variants}">
            <fmt:formatNumber value="${variants[0].price}" type="currency" currencySymbol="₹"/>
          </c:when>
          <c:otherwise>—</c:otherwise>
        </c:choose>
      </div>

      <hr class="divider">

      <c:if test="${not empty product.description}">
        <div class="product-info__desc">${product.description}</div>
        <hr class="divider">
      </c:if>

      <%-- ── Variant selectors ──────────────────────────────────────────────── --%>
      <c:choose>
        <c:when test="${not empty variants}">

          <%-- Color selector --%>
          <div class="variant-section">
            <div class="variant-section__label">Color: <span id="selected-color-name" style="color:var(--text-primary);text-transform:none;letter-spacing:0;font-weight:600;">—</span></div>
            <div class="color-selector" id="color-selector">
              <%-- JS builds unique color swatches from variants --%>
            </div>
          </div>

          <%-- Size selector --%>
          <div class="variant-section">
            <div class="variant-section__label">Size: <span id="selected-size-name" style="color:var(--text-primary);text-transform:none;letter-spacing:0;font-weight:600;">—</span></div>
            <div class="size-selector" id="size-selector">
              <%-- JS builds size buttons after color is selected --%>
            </div>
          </div>

          <%-- Stock indicator --%>
          <div id="stock-indicator"></div>

          <%-- Embed variants data for JS --%>
          <script id="variants-data" type="application/json">
            [<c:forEach var="v" items="${variants}" varStatus="vs">
              {"id":${v.id},"sku":"${v.sku}","price":${v.price},"stock":${v.stock},
               "sizeId":${v.size.id},"sizeName":"${v.size.name}",
               "colorId":${v.color.id},"colorName":"${v.color.name}","colorHex":"${v.color.hexCode}",
               "active":${v.active}}<c:if test="${!vs.last}">,</c:if>
            </c:forEach>]
          </script>

          <form id="add-to-cart-form" action="${pageContext.request.contextPath}/cart" method="POST">
            <input type="hidden" name="action" value="add">
            <input type="hidden" name="productId" value="${product.id}">
            <input type="hidden" name="variantId" id="selected-variant-id" value="">
            <input type="hidden" name="quantity" value="1">
            <button type="submit" class="add-to-cart-btn" id="add-to-cart-btn" disabled>
              Select a size &amp; color
            </button>
          </form>

        </c:when>
        <c:otherwise>
          <div style="padding:16px;background:#fce4ec;border-radius:var(--radius-sm);color:#c62828;font-size:14px;">
            This product is currently unavailable. Check back soon.
          </div>
        </c:otherwise>
      </c:choose>

      <%-- Back to shop --%>
      <a href="${pageContext.request.contextPath}/shop"
         style="font-size:13px;color:var(--text-muted);margin-top:8px;">← Back to shop</a>
    </div>
  </div>
</div>

<script>
(function () {
  const data = JSON.parse(document.getElementById('variants-data')?.textContent || '[]');
  if (!data.length) return;

  const colorSel   = document.getElementById('color-selector');
  const sizeSel    = document.getElementById('size-selector');
  const priceEl    = document.getElementById('variant-price');
  const stockEl    = document.getElementById('stock-indicator');
  const variantIn  = document.getElementById('selected-variant-id');
  const addBtn     = document.getElementById('add-to-cart-btn');
  const colorName  = document.getElementById('selected-color-name');
  const sizeName   = document.getElementById('selected-size-name');

  let selectedColorId = null;
  let selectedSizeId  = null;

  // ── Build unique color swatches ──
  const colors = [];
  const seen   = new Set();
  data.forEach(v => {
    if (!seen.has(v.colorId)) { seen.add(v.colorId); colors.push({id: v.colorId, name: v.colorName, hex: v.colorHex}); }
  });

  colors.forEach(c => {
    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'color-swatch';
    btn.style.background = c.hex;
    btn.title = c.name;
    btn.setAttribute('aria-label', c.name);
    btn.dataset.colorId = c.id;
    btn.onclick = () => selectColor(c.id, c.name, btn);
    colorSel.appendChild(btn);
  });

  function selectColor(id, name, btn) {
    selectedColorId = id;
    colorName.textContent = name;
    document.querySelectorAll('.color-swatch').forEach(b => b.classList.remove('selected'));
    btn.classList.add('selected');
    buildSizes();
    resetVariant();
  }

  function buildSizes() {
    sizeSel.innerHTML = '';
    selectedSizeId = null;
    sizeName.textContent = '—';
    const available = data.filter(v => v.colorId == selectedColorId && v.active);
    const sizes = [];
    const seenS = new Set();
    data.filter(v => v.colorId == selectedColorId).forEach(v => {
      if (!seenS.has(v.sizeId)) { seenS.add(v.sizeId); sizes.push({id: v.sizeId, name: v.sizeName}); }
    });
    sizes.forEach(s => {
      const inStock = available.some(v => v.sizeId == s.id && v.stock > 0);
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'size-btn';
      btn.textContent = s.name;
      btn.disabled = !inStock;
      btn.dataset.sizeId = s.id;
      btn.onclick = () => selectSize(s.id, s.name, btn);
      sizeSel.appendChild(btn);
    });
  }

  function selectSize(id, name, btn) {
    selectedSizeId = id;
    sizeName.textContent = name;
    document.querySelectorAll('.size-btn').forEach(b => b.classList.remove('selected'));
    btn.classList.add('selected');
    updateVariant();
  }

  function resetVariant() {
    variantIn.value = '';
    addBtn.disabled = true;
    addBtn.textContent = 'Select a size';
    priceEl.textContent = '—';
    stockEl.innerHTML = '';
  }

  function updateVariant() {
    const v = data.find(v => v.colorId == selectedColorId && v.sizeId == selectedSizeId && v.active);
    if (!v) { resetVariant(); return; }

    variantIn.value = v.id;
    priceEl.textContent = '₹' + v.price.toFixed(2);

    if (v.stock <= 0) {
      stockEl.innerHTML = '<span class="stock-badge stock-badge--out">Out of Stock</span>';
      addBtn.disabled = true;
      addBtn.textContent = 'Out of Stock';
    } else if (v.stock <= 5) {
      stockEl.innerHTML = `<span class="stock-badge stock-badge--low">Only ${v.stock} left</span>`;
      addBtn.disabled = false;
      addBtn.textContent = 'Add to Cart';
    } else {
      stockEl.innerHTML = '<span class="stock-badge stock-badge--in">In Stock</span>';
      addBtn.disabled = false;
      addBtn.textContent = 'Add to Cart';
    }
  }

  // Auto-select first available color
  const firstSwatch = colorSel.querySelector('.color-swatch');
  if (firstSwatch) firstSwatch.click();

  // Thumbnail switcher
  window.setMain = function(src, thumb) {
    document.getElementById('main-img').src = src;
    document.querySelectorAll('.product-gallery__thumb').forEach(t => t.classList.remove('active'));
    thumb.classList.add('active');
  };
})();
</script>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
