<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Login — FashionStore" scope="request"/>
<c:set var="extraCss" value="auth.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>

<main class="auth-layout">
    <!-- Visual Panel -->
    <div class="auth-visual">
        <div class="auth-visual__img" style="background:var(--black);"></div>
        <div style="position:absolute;inset:0;background:linear-gradient(135deg,rgba(0,0,0,0.7),rgba(0,0,0,0.4));"></div>
        <div class="auth-visual__content">
            <div class="auth-visual__logo">FASHIONSTORE</div>
            <p class="auth-visual__tagline">Premium fashion crafted<br>for every chapter of your story.</p>
        </div>
    </div>

    <!-- Form Panel -->
    <div class="auth-form-side">
        <div class="auth-form-wrap">
            <h2>Welcome back</h2>
            <p class="auth-subtitle">Sign in to your account to continue.</p>

            <c:if test="${not empty error}">
                <div style="background:var(--error-bg);color:var(--error);border-radius:var(--radius-sm);padding:12px 16px;font-size:14px;margin-bottom:20px;">
                    ${error}
                </div>
            </c:if>

            <form class="auth-form" action="${pageContext.request.contextPath}/login" method="POST" data-validate>
                <div class="input-group">
                    <label class="input-label" for="email">Email address</label>
                    <input class="input" type="email" id="email" name="email" required autocomplete="email" placeholder="you@example.com">
                    <span class="input-error-msg"></span>
                </div>
                <div class="input-group">
                    <label class="input-label" for="password">Password</label>
                    <div class="password-toggle">
                        <input class="input" type="password" id="password" name="password" required autocomplete="current-password" placeholder="Your password">
                        <button type="button" class="password-toggle__btn" onclick="this.previousElementSibling.type=this.previousElementSibling.type==='password'?'text':'password'">
                            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                        </button>
                    </div>
                    <span class="input-error-msg"></span>
                </div>
                <button type="submit" class="btn btn--primary btn--full btn--lg">Sign In</button>
            </form>

            <p class="auth-switch">Don't have an account? <a href="${pageContext.request.contextPath}/register">Create one</a></p>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
