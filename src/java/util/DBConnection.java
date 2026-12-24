/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package util;

import java.sql.Connection;
import java.sql.SQLException;
import javax.naming.Context;
import javax.naming.InitialContext;
import javax.naming.NamingException;
import javax.sql.DataSource;

public class DBConnection {

    public static Connection getConnection() throws SQLException {
        try {
            Context context = new InitialContext();
            DataSource dataSource = (DataSource)
                    context.lookup("jdbc/myDatasource");
            return dataSource.getConnection();
        } catch (NamingException ex) {
            throw new SQLException(
                    "Unable to locate TIGO database resource.", ex);
        }
    }
}
