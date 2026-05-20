package com.fashionstore.controller;

import com.fashionstore.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;

@WebServlet("/test-db")
public class TestDBServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");

        try (Connection conn = DBConnection.getConnection();
             PrintWriter out = response.getWriter()) {
             
            if (conn != null) {
                out.println("<h1>DB Connected Successfully</h1>");
            } else {
                out.println("<h1>DB Connection Failed</h1>");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
