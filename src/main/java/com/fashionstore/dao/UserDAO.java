package com.fashionstore.dao;

import com.fashionstore.model.User;

public interface UserDAO {
    User getUserByEmail(String email);
    boolean registerUser(User user);
    User loginUser(String email, String password);
}
