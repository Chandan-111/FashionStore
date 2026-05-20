<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Checkout — FashionStore" scope="request"/>
<c:set var="extraCss" value="product.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<style>
  /* ── Checkout page overrides ─────────────────────────────────────────── */
  .checkout-page-header {
    border-bottom: 1px solid var(--surface-hi);
    padding: 32px 0;
    background: var(--white);
  }
  .checkout-page-header h1 {
    font-size: 28px;
    font-weight: 700;
    letter-spacing: -0.02em;
  }
  .checkout-breadcrumb {
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 12px;
    color: var(--text-muted);
    margin-bottom: 8px;
    letter-spacing: 0.04em;
  }
  .checkout-breadcrumb span { color: var(--text-primary); font-weight: 500; }

  /* ── Section sub-heading ─────────────────────────────────────────────── */
  .checkout-section-label {
    display: flex;
    align-items: center;
    gap: 12px;
    font-size: 11px;
    font-weight: 700;
    letter-spacing: 0.1em;
    text-transform: uppercase;
    color: var(--text-muted);
    margin-bottom: 18px;
    margin-top: 4px;
  }
  .checkout-section-label::after {
    content: '';
    flex: 1;
    height: 1px;
    background: var(--surface-hi);
  }

  /* ── Two-column input grid ───────────────────────────────────────────── */
  .input-grid-2 {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 16px;
  }
  @media (max-width: 540px) {
    .input-grid-2 { grid-template-columns: 1fr; }
  }

  /* ── Enhanced input styling ──────────────────────────────────────────── */
  .input-enhanced {
    width: 100%;
    padding: 13px 16px;
    border: 1.5px solid var(--surface-hi);
    border-radius: var(--radius-md);
    background: var(--white);
    color: var(--text-primary);
    font-size: 14.5px;
    font-family: var(--font-body);
    transition: border-color var(--transition), box-shadow var(--transition), background var(--transition);
    outline: none;
    -webkit-appearance: none;
  }
  .input-enhanced:hover {
    border-color: var(--outline-md);
  }
  .input-enhanced:focus {
    border-color: var(--black);
    box-shadow: 0 0 0 4px rgba(26,26,26,0.07);
    background: var(--white);
  }
  .input-enhanced::placeholder {
    color: var(--outline-md);
    font-size: 13.5px;
  }
  .input-enhanced.select-input {
    appearance: none;
    background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='14' height='14' fill='%23747878' viewBox='0 0 16 16'%3E%3Cpath d='M7.247 11.14L2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");
    background-repeat: no-repeat;
    background-position: right 14px center;
    padding-right: 40px;
    cursor: pointer;
  }

  /* ── Input label refined ─────────────────────────────────────────────── */
  .input-label-enhanced {
    font-size: 11.5px;
    font-weight: 600;
    letter-spacing: 0.06em;
    text-transform: uppercase;
    color: var(--text-secondary);
    margin-bottom: 7px;
    display: block;
  }
  .input-label-enhanced .required-star {
    color: var(--error);
    margin-left: 2px;
  }

  /* ── Place order button ──────────────────────────────────────────────── */
  .checkout-submit-btn {
    width: 100%;
    padding: 17px 32px;
    background: var(--black);
    color: var(--white);
    border: none;
    border-radius: var(--radius-md);
    font-size: 13px;
    font-weight: 700;
    letter-spacing: 0.1em;
    text-transform: uppercase;
    cursor: pointer;
    transition: background var(--transition), transform var(--transition), box-shadow var(--transition);
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;
    margin-top: 8px;
  }
  .checkout-submit-btn:hover {
    background: #222;
    transform: translateY(-1px);
    box-shadow: 0 6px 20px rgba(0,0,0,0.18);
  }
  .checkout-submit-btn:active {
    transform: translateY(0);
    box-shadow: none;
  }

  /* ── Security line ───────────────────────────────────────────────────── */
  .secure-note {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 6px;
    font-size: 12px;
    color: var(--text-muted);
    margin-top: 12px;
  }
</style>

<div class="checkout-page-header">
    <div class="container">
        <div class="checkout-breadcrumb">
            <a href="${pageContext.request.contextPath}/cart">Cart</a>
            <svg width="12" height="12" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"/></svg>
            <span>Checkout</span>
        </div>
        <h1>Checkout</h1>
    </div>
</div>

<div class="container" style="padding-top:40px;padding-bottom:80px;">
    <div class="checkout-layout">

        <!-- ── Shipping Form ─────────────────────────────────────────── -->
        <div>
            <c:if test="${not empty error}">
                <div style="background:var(--error-bg);color:var(--error);border-radius:var(--radius-md);padding:14px 18px;font-size:13.5px;margin-bottom:24px;display:flex;align-items:center;gap:10px;">
                    <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
                    ${error}
                </div>
            </c:if>

            <div class="form-section" style="padding:32px;">
                <div class="form-section__title" style="font-size:17px;font-weight:700;margin-bottom:24px;">Shipping Information</div>

                <form action="${pageContext.request.contextPath}/checkout" method="POST" data-validate style="display:flex;flex-direction:column;gap:18px;">

                    <!-- ─ Contact Details ─ -->
                    <div class="checkout-section-label">Contact Details</div>

                    <!-- Full Name -->
                    <div class="input-group">
                        <label class="input-label-enhanced" for="fullName">
                            Full Name <span class="required-star">*</span>
                        </label>
                        <input
                            type="text"
                            id="fullName"
                            name="fullName"
                            class="input-enhanced"
                            placeholder="e.g. Priya Sharma"
                            value="${param.fullName}"
                            required
                            autocomplete="name"
                        />
                    </div>

                    <!-- Email + Phone (2-col) -->
                    <div class="input-grid-2">
                        <div class="input-group">
                            <label class="input-label-enhanced" for="email">
                                Email Address <span class="required-star">*</span>
                            </label>
                            <input
                                type="email"
                                id="email"
                                name="email"
                                class="input-enhanced"
                                placeholder="you@example.com"
                                value="${param.email}"
                                required
                                autocomplete="email"
                            />
                        </div>
                        <div class="input-group">
                            <label class="input-label-enhanced" for="phone">
                                Phone Number <span class="required-star">*</span>
                            </label>
                            <input
                                type="tel"
                                id="phone"
                                name="phone"
                                class="input-enhanced"
                                placeholder="+91 98765 43210"
                                value="${param.phone}"
                                required
                                autocomplete="tel"
                            />
                        </div>
                    </div>

                    <!-- ─ Delivery Address ─ -->
                    <div class="checkout-section-label" style="margin-top:8px;">Delivery Address</div>

                    <!-- Address Line 1 -->
                    <div class="input-group">
                        <label class="input-label-enhanced" for="addressLine1">
                            Address Line 1 <span class="required-star">*</span>
                        </label>
                        <input
                            type="text"
                            id="addressLine1"
                            name="addressLine1"
                            class="input-enhanced"
                            placeholder="House / Flat No., Street, Area"
                            value="${param.addressLine1}"
                            required
                            autocomplete="address-line1"
                        />
                    </div>

                    <!-- Address Line 2 -->
                    <div class="input-group">
                        <label class="input-label-enhanced" for="addressLine2">
                            Address Line 2 <span style="color:var(--text-muted);font-weight:400;">(Optional)</span>
                        </label>
                        <input
                            type="text"
                            id="addressLine2"
                            name="addressLine2"
                            class="input-enhanced"
                            placeholder="Landmark, Apartment, Suite, etc."
                            value="${param.addressLine2}"
                            autocomplete="address-line2"
                        />
                    </div>

                    <!-- City + State (2-col) -->
                    <div class="input-grid-2">
                        <div class="input-group">
                            <label class="input-label-enhanced" for="city">
                                City <span class="required-star">*</span>
                            </label>
                            <input
                                type="text"
                                id="city"
                                name="city"
                                class="input-enhanced"
                                placeholder="e.g. Mumbai"
                                value="${param.city}"
                                required
                                autocomplete="address-level2"
                            />
                        </div>
                        <div class="input-group">
                            <label class="input-label-enhanced" for="state">
                                State <span class="required-star">*</span>
                            </label>
                            <input
                                type="text"
                                id="state"
                                name="state"
                                class="input-enhanced"
                                placeholder="e.g. Maharashtra"
                                value="${param.state}"
                                required
                                autocomplete="address-level1"
                            />
                        </div>
                    </div>

                    <!-- Postal Code + Country (2-col) -->
                    <div class="input-grid-2">
                        <div class="input-group">
                            <label class="input-label-enhanced" for="postalCode">
                                Postal Code <span class="required-star">*</span>
                            </label>
                            <input
                                type="text"
                                id="postalCode"
                                name="postalCode"
                                class="input-enhanced"
                                placeholder="e.g. 400001"
                                value="${param.postalCode}"
                                required
                                autocomplete="postal-code"
                                inputmode="numeric"
                            />
                        </div>
                        <div class="input-group">
                            <label class="input-label-enhanced" for="country">
                                Country <span class="required-star">*</span>
                            </label>
                            <select
                                id="country"
                                name="country"
                                class="input-enhanced select-input"
                                required
                                autocomplete="country"
                            >
                                <option value="" disabled <c:if test="${empty param.country}">selected</c:if>>Select country</option>
                                <option value="India"        <c:if test="${param.country == 'India'}">selected</c:if>>India</option>
                                <option value="United States"<c:if test="${param.country == 'United States'}">selected</c:if>>United States</option>
                                <option value="United Kingdom"<c:if test="${param.country == 'United Kingdom'}">selected</c:if>>United Kingdom</option>
                                <option value="Canada"       <c:if test="${param.country == 'Canada'}">selected</c:if>>Canada</option>
                                <option value="Australia"    <c:if test="${param.country == 'Australia'}">selected</c:if>>Australia</option>
                                <option value="Germany"      <c:if test="${param.country == 'Germany'}">selected</c:if>>Germany</option>
                                <option value="France"       <c:if test="${param.country == 'France'}">selected</c:if>>France</option>
                                <option value="Singapore"    <c:if test="${param.country == 'Singapore'}">selected</c:if>>Singapore</option>
                                <option value="UAE"          <c:if test="${param.country == 'UAE'}">selected</c:if>>UAE</option>
                                <option value="Other"        <c:if test="${param.country == 'Other'}">selected</c:if>>Other</option>
                            </select>
                        </div>
                    </div>

                    <!-- Submit -->
                    <button type="submit" class="checkout-submit-btn">
                        <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
                        Place Order
                    </button>
                    <div class="secure-note">
                        <svg width="13" height="13" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                        Secured with 256-bit SSL encryption
                    </div>
                </form>
            </div>
        </div>

        <!-- ── Order Summary ─────────────────────────────────────────── -->
        <div>
            <div class="order-summary-card">
                <div class="order-summary-card__title">Order Summary</div>
                <c:forEach var="item" items="${cartItems}">
                    <div style="display:flex;justify-content:space-between;align-items:start;padding:12px 0;border-bottom:1px solid var(--surface);gap:16px;">
                        <div>
                            <div style="font-size:14px;font-weight:500;">${item.productVariant.product.name}</div>
                            <div style="font-size:12px;color:var(--text-muted);margin-top:2px;">
                                ${item.productVariant.size.name} · ${item.productVariant.color.name} × ${item.quantity}
                            </div>
                        </div>
                        <div style="font-size:14px;font-weight:600;white-space:nowrap;">
                            <fmt:formatNumber value="${item.getItemTotal()}" type="currency" currencySymbol="₹"/>
                        </div>
                    </div>
                </c:forEach>
                <div class="order-summary-row"><span>Shipping</span><span style="color:var(--accent);font-weight:500;">Free</span></div>
                <div class="order-summary-row order-summary-row--total">
                    <span>Grand Total</span>
                    <fmt:formatNumber value="${grandTotal}" type="currency" currencySymbol="₹"/>
                </div>
                <div class="trust-indicators">
                    <div class="trust-item">
                        <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                        Secure SSL checkout
                    </div>
                    <div class="trust-item">
                        <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 1 0 .49-3.5"/></svg>
                        30-day returns
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
