<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Create Account — FashionStore" scope="request"/>
<c:set var="extraCss" value="auth.css" scope="request"/>
<%@ include file="/views/common/head.jsp" %>

<main class="auth-layout">
    <div class="auth-visual">
        <div style="position:absolute;inset:0;background:linear-gradient(135deg,rgba(0,0,0,0.7),rgba(0,0,0,0.4));"></div>
        <div class="auth-visual__content">
            <div class="auth-visual__logo">FASHIONSTORE</div>
            <p class="auth-visual__tagline">Join a community of people<br>who dress with intention.</p>
        </div>
    </div>
    <div class="auth-form-side">
        <div class="auth-form-wrap">
            <h2>Create account</h2>
            <p class="auth-subtitle">Join FashionStore today. It's free.</p>

            <c:if test="${not empty error}">
                <div style="background:var(--error-bg);color:var(--error);border-radius:var(--radius-sm);padding:12px 16px;font-size:14px;margin-bottom:20px;">${error}</div>
            </c:if>

            <form class="auth-form" action="${pageContext.request.contextPath}/register" method="POST" data-validate>
                <div class="input-group">
                    <label class="input-label" for="fullName">Full name</label>
                    <input class="input" type="text" id="fullName" name="name" required placeholder="Your full name">
                    <span class="input-error-msg"></span>
                </div>
                <div class="input-group">
                    <label class="input-label" for="email">Email address</label>
                    <input class="input" type="email" id="email" name="email" required placeholder="you@example.com">
                    <span class="input-error-msg"></span>
                </div>
                <div class="input-group">
                    <label class="input-label" for="password">Password</label>
                    <div class="password-toggle">
                        <input class="input" type="password" id="password" name="password" required placeholder="At least 8 characters">
                        <button type="button" class="password-toggle__btn" onclick="this.previousElementSibling.type=this.previousElementSibling.type==='password'?'text':'password'">
                            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                        </button>
                    </div>
                    <span class="input-error-msg"></span>
                </div>
                <button type="submit" class="btn btn--primary btn--full btn--lg">Create Account</button>
            </form>
            <p class="auth-switch">Already have an account? <a href="${pageContext.request.contextPath}/login">Sign in</a></p>
        </div>
    </div>
</main>

<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
