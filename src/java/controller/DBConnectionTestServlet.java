/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import util.DBConnection;

@WebServlet("/testDBConnection")
public class DBConnectionTestServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");

        try (Connection connection = DBConnection.getConnection()) {
            if (connection.isValid(2)) {
                response.getWriter().println(
                        "TIGO Derby database connection successful.");
            } else {
                response.getWriter().println(
                        "TIGO Derby database connection is not valid.");
            }
        } catch (SQLException ex) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().println(
                    "TIGO Derby database connection failed: "
                    + ex.getMessage());
            if (ex.getCause() != null) {
                response.getWriter().println(
                        "Cause: " + ex.getCause().getMessage());
            }
        }
    }
}

