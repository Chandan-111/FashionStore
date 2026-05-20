<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Order Confirmed — FashionStore" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<div class="flex-center" style="min-height:70vh;flex-direction:column;padding:80px 24px;text-align:center;">
    <div style="width:72px;height:72px;border-radius:50%;background:var(--success-bg);display:flex;align-items:center;justify-content:center;margin:0 auto 28px;font-size:32px;">✓</div>
    <h1 style="font-size:32px;margin-bottom:12px;">Order Confirmed</h1>
    <p style="color:var(--text-muted);max-width:420px;margin:0 auto 12px;line-height:1.7;font-size:16px;">
        Your order has been placed successfully and is now being processed.
    </p>
    <c:if test="${not empty orderNumber}">
        <p style="font-size:14px;color:var(--text-muted);margin-bottom:36px;">Order reference: <strong style="color:var(--text-primary);font-family:var(--font-heading);">${orderNumber}</strong></p>
    </c:if>
    <div style="display:flex;gap:12px;justify-content:center;flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/orders" class="btn btn--primary btn--lg">View My Orders</a>
        <a href="${pageContext.request.contextPath}/shop" class="btn btn--outline btn--lg">Continue Shopping</a>
    </div>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
