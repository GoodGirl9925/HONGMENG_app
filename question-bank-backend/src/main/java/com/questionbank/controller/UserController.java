package com.questionbank.controller;

import com.questionbank.entity.User;
import com.questionbank.repository.UserRepository;
import com.questionbank.util.ApiResponse;
import com.questionbank.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.util.DigestUtils;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.concurrent.TimeUnit;

/**
 * 用户认证控制器
 * 提供账号密码登录、注册、获取邮箱验证码三个接口
 */
@RestController
public class UserController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private JwtUtil jwtUtil;

    @Autowired
    private StringRedisTemplate redisTemplate;

    private static final String REDIS_CODE_PREFIX = "email:code:";
    private static final long CODE_EXPIRE_MINUTES = 5;

    /**
     * 账号密码登录
     * GET /loginByAccount?account=xxx&password=xxx&accountType=2
     *
     * @param account     账号（用户名或邮箱）
     * @param password    明文密码
     * @param accountType 账号类型（前端固定传 2，后端不强制校验）
     * @return JWT token 字符串
     */
    @GetMapping("/loginByAccount")
    public ApiResponse loginByAccount(
            @RequestParam String account,
            @RequestParam String password,
            @RequestParam(defaultValue = "2") Integer accountType) {
        try {
            // 先按用户名查，再按邮箱查
            Optional<User> userOpt = userRepository.findByUsername(account);
            if (!userOpt.isPresent()) {
                userOpt = userRepository.findByEmail(account);
            }
            if (!userOpt.isPresent()) {
                return ApiResponse.error(500, "账号不存在");
            }

            User user = userOpt.get();

            if (user.getStatus() != null && user.getStatus() == 0) {
                return ApiResponse.error(500, "账号已被禁用");
            }

            // 密码使用 MD5 加密后比对
            String encodedPassword = DigestUtils.md5DigestAsHex(password.getBytes());
            if (!encodedPassword.equals(user.getPassword())) {
                return ApiResponse.error(500, "密码错误");
            }

            String token = jwtUtil.generateToken(user.getId(), user.getUsername());
            return ApiResponse.success(token);

        } catch (Exception e) {
            return ApiResponse.error(500, "登录失败: " + e.getMessage());
        }
    }

    /**
     * 用户注册
     * POST /register
     * Body（JSON）: { memberPwd, realeMail, param2(账号), param3(邮箱验证码), param4(uuid) }
     *
     * @param params 注册参数
     * @return 注册结果
     */
    @PostMapping("/register")
    public ApiResponse register(@RequestBody Map<String, String> params) {
        try {
            String password = params.get("memberPwd");
            String email = params.get("realeMail");
            String account = params.get("param2");
            String code = params.get("param3");
            String uuid = params.get("param4");

            if (password == null || email == null || account == null || code == null || uuid == null) {
                return ApiResponse.badRequest("参数不完整");
            }

            // 从 Redis 中校验邮箱验证码
            String redisKey = REDIS_CODE_PREFIX + uuid;
            String storedCode = redisTemplate.opsForValue().get(redisKey);
            if (storedCode == null) {
                return ApiResponse.error(500, "验证码已过期，请重新获取");
            }
            if (!storedCode.equals(code)) {
                return ApiResponse.error(500, "验证码错误");
            }

            // 检查账号和邮箱是否已存在
            if (userRepository.findByUsername(account).isPresent()) {
                return ApiResponse.error(500, "账号已存在");
            }
            if (userRepository.findByEmail(email).isPresent()) {
                return ApiResponse.error(500, "邮箱已被注册");
            }

            // 密码 MD5 加密后存储
            String encodedPassword = DigestUtils.md5DigestAsHex(password.getBytes());
            User user = new User(account, encodedPassword, email);
            userRepository.save(user);

            // 注册成功后删除验证码
            redisTemplate.delete(redisKey);

            return ApiResponse.success("注册成功");

        } catch (Exception e) {
            return ApiResponse.error(500, "注册失败: " + e.getMessage());
        }
    }

    /**
     * 获取邮箱验证码（本地开发版：验证码直接在后端日志和响应中返回，无需邮件服务）
     * GET /getEmailCode?email=xxx&codeType=1
     *
     * @param email    目标邮箱
     * @param codeType 验证码类型：1=登录，2=注册
     * @return 包含验证码和 UUID 的数据对象
     */
    @GetMapping("/getEmailCode")
    public ApiResponse getEmailCode(
            @RequestParam String email,
            @RequestParam(defaultValue = "1") Integer codeType) {
        try {
            // 生成 6 位随机数字验证码
            String code = String.format("%06d", new Random().nextInt(1000000));
            String uuid = UUID.randomUUID().toString();
            long expireTime = System.currentTimeMillis() + CODE_EXPIRE_MINUTES * 60 * 1000;

            // 验证码存入 Redis，5 分钟后自动过期
            String redisKey = REDIS_CODE_PREFIX + uuid;
            redisTemplate.opsForValue().set(redisKey, code, CODE_EXPIRE_MINUTES, TimeUnit.MINUTES);

            // 本地开发：将验证码打印到控制台，方便调试
            System.out.println("========== [本地开发] 邮箱验证码 ==========");
            System.out.println("邮箱     : " + email);
            System.out.println("验证码   : " + code);
            System.out.println("UUID     : " + uuid);
            System.out.println("类型     : " + (codeType == 1 ? "登录" : "注册"));
            System.out.println("=========================================");

            Map<String, Object> data = new HashMap<>();
            data.put("email", email);
            data.put("code", code);           // 本地开发直接返回验证码，生产环境应改为发送邮件
            data.put("expireTime", expireTime);
            data.put("accountType", codeType);
            data.put("uuid", uuid);

            return ApiResponse.success(data);

        } catch (Exception e) {
            return ApiResponse.error(500, "获取验证码失败: " + e.getMessage());
        }
    }
}
