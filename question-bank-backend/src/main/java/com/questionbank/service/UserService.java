package com.questionbank.service;

import com.questionbank.entity.User;
import com.questionbank.repository.UserRepository;
import com.questionbank.util.EncryptUtil;
import com.questionbank.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Optional;

@Service
public class UserService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * 账号密码登录，返回 JWT token，失败返回 null
     */
    public String loginByAccount(String account, String password) {
        Optional<User> userOpt = userRepository.findByUsername(account);
        if (!userOpt.isPresent()) {
            userOpt = userRepository.findByEmail(account);
        }
        if (!userOpt.isPresent()) {
            return null;
        }
        User user = userOpt.get();
        if (!verifyPassword(password, user.getPassword())) {
            return null;
        }
        return jwtUtil.generateToken(user.getId(), user.getUsername());
    }

    /**
     * 注册新用户，返回保存后的用户对象
     */
    public User register(String account, String password, String email) {
        if (userRepository.findByUsername(account).isPresent()) {
            throw new RuntimeException("账号已存在");
        }
        if (email != null && !email.isEmpty() && userRepository.findByEmail(email).isPresent()) {
            throw new RuntimeException("邮箱已被注册");
        }
        String salt = EncryptUtil.generateSalt();
        String encryptedPassword = salt + ":" + EncryptUtil.encryptPassword(password, salt);
        User user = new User(account, encryptedPassword, email);
        user.setCreatedAt(LocalDateTime.now());
        user.setUpdatedAt(LocalDateTime.now());
        return userRepository.save(user);
    }

    /**
     * 验证密码，支持 "salt:hash" 格式和旧版 MD5 格式
     */
    private boolean verifyPassword(String rawPassword, String storedPassword) {
        if (storedPassword != null && storedPassword.contains(":")) {
            String[] parts = storedPassword.split(":", 2);
            return EncryptUtil.encryptPassword(rawPassword, parts[0]).equals(parts[1]);
        }
        return storedPassword != null && storedPassword.equals(EncryptUtil.md5(rawPassword));
    }
}
