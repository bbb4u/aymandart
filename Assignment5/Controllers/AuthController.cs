using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudentManagementApi.Data;
using StudentManagementApi.DTOs;
using StudentManagementApi.Models;
using StudentManagementApi.Services;

namespace StudentManagementApi.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Produces("application/json")]
    public class AuthController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly IPasswordHasherService _passwordHasher;
        private readonly ITokenService _tokenService;
        private readonly ILogger<AuthController> _logger;

        public AuthController(
            ApplicationDbContext context,
            IPasswordHasherService passwordHasher,
            ITokenService tokenService,
            ILogger<AuthController> logger)
        {
            _context = context;
            _passwordHasher = passwordHasher;
            _tokenService = tokenService;
            _logger = logger;
        }

        /// <summary>
        /// تسجيل مستخدم جديد
        /// </summary>
        /// <param name="dto">بيانات التسجيل</param>
        /// <response code="201">تم إنشاء الحساب بنجاح</response>
        /// <response code="400">بيانات الإدخال غير صالحة</response>
        /// <response code="409">البريد الإلكتروني مسجل مسبقاً</response>
        [HttpPost("register")]
        [ProducesResponseType(typeof(AuthResponseDto), StatusCodes.Status201Created)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status409Conflict)]
        public async Task<IActionResult> Register([FromBody] RegisterRequestDto dto)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            var emailNormalized = dto.Email.Trim().ToLower();

            // فحص عدم تكرار البريد الإلكتروني
            var emailExists = await _context.Users.AnyAsync(u => u.Email.ToLower() == emailNormalized);
            if (emailExists)
            {
                return StatusCode(StatusCodes.Status409Conflict, new
                {
                    statusCode = 409,
                    message = "البريد الإلكتروني مسجل مسبقاً (Email is already registered)."
                });
            }

            // تجزئة كلمة المرور
            var hashedPassword = _passwordHasher.HashPassword(dto.Password);

            var user = new User
            {
                Username = dto.Username.Trim(),
                Email = emailNormalized,
                PasswordHash = hashedPassword,
                Role = string.IsNullOrWhiteSpace(dto.Role) ? "Student" : dto.Role.Trim(),
                CreatedAt = DateTime.UtcNow
            };

            _context.Users.Add(user);
            await _context.SaveChangesAsync();

            _logger.LogInformation("New user registered successfully with Email: {Email}", user.Email);

            // توليد رمز JWT تلقائياً عند التسجيل
            var (token, expiration) = _tokenService.GenerateToken(user);

            var response = new AuthResponseDto
            {
                Token = token,
                Expiration = expiration,
                User = new UserDto
                {
                    Id = user.Id,
                    Username = user.Username,
                    Email = user.Email,
                    Role = user.Role,
                    CreatedAt = user.CreatedAt
                }
            };

            return StatusCode(StatusCodes.Status201Created, response);
        }

        /// <summary>
        /// تسجيل الدخول والحصول على رمز JWT
        /// </summary>
        /// <param name="dto">بيانات الدخول</param>
        /// <response code="200">تم تسجيل الدخول بنجاح مع التوكن</response>
        /// <response code="400">بيانات الإدخال غير صالحة</response>
        /// <response code="401">البريد الإلكتروني أو كلمة المرور غير صحيحة</response>
        [HttpPost("login")]
        [ProducesResponseType(typeof(AuthResponseDto), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        public async Task<IActionResult> Login([FromBody] LoginRequestDto dto)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            var emailNormalized = dto.Email.Trim().ToLower();

            var user = await _context.Users.FirstOrDefaultAsync(u => u.Email.ToLower() == emailNormalized);
            if (user == null || !_passwordHasher.VerifyPassword(dto.Password, user.PasswordHash))
            {
                return Unauthorized(new
                {
                    statusCode = 401,
                    message = "البريد الإلكتروني أو كلمة المرور غير صحيحة (Invalid email or password)."
                });
            }

            var (token, expiration) = _tokenService.GenerateToken(user);

            var response = new AuthResponseDto
            {
                Token = token,
                Expiration = expiration,
                User = new UserDto
                {
                    Id = user.Id,
                    Username = user.Username,
                    Email = user.Email,
                    Role = user.Role,
                    CreatedAt = user.CreatedAt
                }
            };

            _logger.LogInformation("User {Email} logged in successfully.", user.Email);

            return Ok(response);
        }

        /// <summary>
        /// نقطة نهاية محمية تقرأ Claims المستخدم الحالي من التوكن مباشرة
        /// </summary>
        /// <response code="200">بيانات المستخدم الحالي والـ Claims</response>
        /// <response code="401">غير مصرح - التوكن مفقود أو غير صالح</response>
        [Authorize]
        [HttpGet("me")]
        [ProducesResponseType(typeof(UserProfileDto), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        public async Task<IActionResult> GetCurrentUser()
        {
            // قراءة Claims من التوكن مباشرة
            var userIdClaim = User.FindFirstValue(ClaimTypes.NameIdentifier) 
                              ?? User.FindFirstValue("sub");
            var usernameClaim = User.FindFirstValue(ClaimTypes.Name);
            var emailClaim = User.FindFirstValue(ClaimTypes.Email);
            var roleClaim = User.FindFirstValue(ClaimTypes.Role);

            if (string.IsNullOrEmpty(userIdClaim) || !int.TryParse(userIdClaim, out var userId))
            {
                return Unauthorized(new { message = "تعذر قراءة هوية المستخدم من الرمز (Invalid user identity in token)." });
            }

            var user = await _context.Users.FindAsync(userId);
            if (user == null)
            {
                return NotFound(new { message = "المستخدم غير موجود بقاعدة البيانات." });
            }

            var claimsDict = User.Claims
                .GroupBy(c => c.Type)
                .ToDictionary(g => g.Key, g => string.Join(", ", g.Select(c => c.Value)));

            var profile = new UserProfileDto
            {
                Id = user.Id,
                Username = user.Username,
                Email = user.Email,
                Role = user.Role,
                Claims = claimsDict
            };

            return Ok(profile);
        }
    }
}
