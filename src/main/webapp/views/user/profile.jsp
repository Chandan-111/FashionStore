<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="My Profile — FashionStore" scope="request"/>
<%@ include file="/views/common/head.jsp" %>
<%@ include file="/views/common/navbar.jsp" %>

<style>
  .profile-page { max-width: 720px; margin: 60px auto; padding: 0 24px 80px; }
  .profile-card { background: white; border-radius: var(--radius-md); border: 1px solid var(--surface-hi); padding: 40px; }
  .profile-avatar { width: 80px; height: 80px; border-radius: 50%; background: var(--black); color: white; display: flex; align-items: center; justify-content: center; font-family: var(--font-heading); font-size: 32px; font-weight: 700; margin-bottom: 24px; }
  .profile-name { font-family: var(--font-heading); font-size: 26px; font-weight: 700; margin-bottom: 4px; }
  .profile-email { font-size: 15px; color: var(--text-muted); margin-bottom: 32px; }
  .profile-divider { border: none; border-top: 1px solid var(--surface-hi); margin: 24px 0; }
  .profile-stat { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; border-bottom: 1px solid var(--surface); }
  .profile-stat:last-child { border-bottom: none; }
  .profile-stat__label { font-size: 14px; color: var(--text-muted); }
  .profile-stat__value { font-size: 14px; font-weight: 600; }
  .profile-actions { display: flex; gap: 12px; margin-top: 32px; flex-wrap: wrap; }
  .flash-info { background: #e8f4fd; border: 1px solid #b3d9f7; color: #1a6496; padding: 12px 16px; border-radius: var(--radius-sm); font-size: 14px; margin-bottom: 20px; }
</style>

<div class="profile-page">
  <c:if test="${not empty sessionScope.profileInfo}">
    <div class="flash-info">${sessionScope.profileInfo}</div>
    <c:remove var="profileInfo" scope="session"/>
  </c:if>

  <div class="profile-card">
    <div class="profile-avatar">
      ${user.fullName.substring(0,1).toUpperCase()}
    </div>
    <div class="profile-name">${user.fullName}</div>
    <div class="profile-email">${user.email}</div>

    <hr class="profile-divider">

    <div class="profile-stat">
      <span class="profile-stat__label">Account Type</span>
      <span class="profile-stat__value">${user.role}</span>
    </div>
    <div class="profile-stat">
      <span class="profile-stat__label">Member Since</span>
      <span class="profile-stat__value">${user.createdAt}</span>
    </div>

    <hr class="profile-divider">

    <div class="profile-actions">
      <a href="${pageContext.request.contextPath}/orders" class="btn btn--outline btn--sm">My Orders</a>
      <a href="${pageContext.request.contextPath}/wishlist" class="btn btn--outline btn--sm">Wishlist</a>
      <a href="${pageContext.request.contextPath}/auth/logout" class="btn btn--ghost btn--sm">Logout</a>
    </div>
  </div>
</div>

<%@ include file="/views/common/footer.jsp" %>
</body>
</html>
