using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudentManagementApi.Data;
using StudentManagementApi.DTOs;
using StudentManagementApi.Models;

namespace StudentManagementApi.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Produces("application/json")]
    [Authorize] // حماية جميع نقاط النهاية للطلاب بـ JWT
    public class StudentsController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly ILogger<StudentsController> _logger;

        public StudentsController(ApplicationDbContext context, ILogger<StudentsController> logger)
        {
            _context = context;
            _logger = logger;
        }

        /// <summary>
        /// جلب قائمة الطلاب مع دعم البحث، التصفية، وتقسيم الصفحات (Pagination)
        /// </summary>
        /// <param name="search">كلمة البحث (في الاسم أو البريد)</param>
        /// <param name="department">فلترة حسب القسم أو التخصص</param>
        /// <param name="page">رقم الصفحة (الافتراضي 1)</param>
        /// <param name="pageSize">عدد العناصر في الصفحة (الافتراضي 10)</param>
        /// <response code="200">تم جلب قائمة الطلاب بنجاح</response>
        /// <response code="401">غير مصرح - التوكن مفقود أو غير صالح</response>
        [HttpGet]
        [ProducesResponseType(typeof(PaginatedResult<StudentResponseDto>), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        public async Task<IActionResult> GetAllStudents(
            [FromQuery] string? search,
            [FromQuery] string? department,
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 10)
        {
            if (page < 1) page = 1;
            if (pageSize < 1) pageSize = 10;
            if (pageSize > 100) pageSize = 100; // منع سحب بيانات ضخمة دفعة واحدة

            var query = _context.Students.AsNoTracking().AsQueryable();

            // دعم البحث في الاسم أو البريد
            if (!string.IsNullOrWhiteSpace(search))
            {
                var term = search.Trim().ToLower();
                query = query.Where(s => s.FullName.ToLower().Contains(term) || s.Email.ToLower().Contains(term));
            }

            // دعم الفلترة حسب القسم
            if (!string.IsNullOrWhiteSpace(department))
            {
                var dept = department.Trim().ToLower();
                query = query.Where(s => s.Department.ToLower() == dept);
            }

            var totalCount = await query.CountAsync();

            var items = await query
                .OrderByDescending(s => s.Id)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .Select(s => new StudentResponseDto
                {
                    Id = s.Id,
                    FullName = s.FullName,
                    Email = s.Email,
                    Department = s.Department,
                    GPA = s.GPA,
                    EnrollmentDate = s.EnrollmentDate,
                    CreatedAt = s.CreatedAt
                })
                .ToListAsync();

            var result = new PaginatedResult<StudentResponseDto>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };

            return Ok(result);
        }

        /// <summary>
        /// جلب تفاصيل طالب واحد بواسطة المعرف (Id)
        /// </summary>
        /// <param name="id">معرف الطالب</param>
        /// <response code="200">تم العثور على الطالب بنجاح</response>
        /// <response code="401">غير مصرح</response>
        /// <response code="404">الطالب غير موجود</response>
        [HttpGet("{id:int}", Name = "GetStudentById")]
        [ProducesResponseType(typeof(StudentResponseDto), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> GetStudentById(int id)
        {
            var student = await _context.Students.AsNoTracking().FirstOrDefaultAsync(s => s.Id == id);
            if (student == null)
            {
                return NotFound(new
                {
                    statusCode = 404,
                    message = $"الطالب ذو المعرف ({id}) غير موجود (Student not found)."
                });
            }

            var dto = new StudentResponseDto
            {
                Id = student.Id,
                FullName = student.FullName,
                Email = student.Email,
                Department = student.Department,
                GPA = student.GPA,
                EnrollmentDate = student.EnrollmentDate,
                CreatedAt = student.CreatedAt
            };

            return Ok(dto);
        }

        /// <summary>
        /// إضافة طالب جديد مع فحص عدم تكرار البريد وإرجاع ترويسة Location
        /// </summary>
        /// <param name="dto">بيانات الطالب الجديد</param>
        /// <response code="201">تم إنشاء الطالب بنجاح مع ترويسة Location</response>
        /// <response code="400">بيانات الإدخال غير صالحة</response>
        /// <response code="401">غير مصرح</response>
        /// <response code="409">البريد الإلكتروني للطالب مكرر</response>
        [HttpPost]
        [ProducesResponseType(typeof(StudentResponseDto), StatusCodes.Status201Created)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status409Conflict)]
        public async Task<IActionResult> CreateStudent([FromBody] CreateStudentDto dto)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            var emailNormalized = dto.Email.Trim().ToLower();

            // فحص عدم تكرار البريد الإلكتروني
            var emailExists = await _context.Students.AnyAsync(s => s.Email.ToLower() == emailNormalized);
            if (emailExists)
            {
                return StatusCode(StatusCodes.Status409Conflict, new
                {
                    statusCode = 409,
                    message = "البريد الإلكتروني للطالب مسجل مسبقاً (Student email already exists)."
                });
            }

            var student = new Student
            {
                FullName = dto.FullName.Trim(),
                Email = emailNormalized,
                Department = dto.Department.Trim(),
                GPA = dto.GPA,
                EnrollmentDate = dto.EnrollmentDate ?? DateTime.UtcNow,
                CreatedAt = DateTime.UtcNow
            };

            _context.Students.Add(student);
            await _context.SaveChangesAsync();

            _logger.LogInformation("Student created with ID {Id} and Email {Email}", student.Id, student.Email);

            var responseDto = new StudentResponseDto
            {
                Id = student.Id,
                FullName = student.FullName,
                Email = student.Email,
                Department = student.Department,
                GPA = student.GPA,
                EnrollmentDate = student.EnrollmentDate,
                CreatedAt = student.CreatedAt
            };

            // إرجاع 201 Created مع ترويسة Location تشير إلى GET /api/students/{id}
            return CreatedAtRoute("GetStudentById", new { id = student.Id }, responseDto);
        }

        /// <summary>
        /// تعديل بيانات طالب مسجل
        /// </summary>
        /// <param name="id">معرف الطالب المطلوب تعديله</param>
        /// <param name="dto">البيانات الجديدة</param>
        /// <response code="200">تم تعديل البيانات بنجاح</response>
        /// <response code="400">بيانات الإدخال غير صالحة</response>
        /// <response code="401">غير مصرح</response>
        /// <response code="404">الطالب غير موجود</response>
        /// <response code="409">البريد الإلكتروني الجديد مستخدم من طالب آخر</response>
        [HttpPut("{id:int}")]
        [ProducesResponseType(typeof(StudentResponseDto), StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        [ProducesResponseType(StatusCodes.Status409Conflict)]
        public async Task<IActionResult> UpdateStudent(int id, [FromBody] UpdateStudentDto dto)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            var student = await _context.Students.FindAsync(id);
            if (student == null)
            {
                return NotFound(new
                {
                    statusCode = 404,
                    message = $"الطالب ذو المعرف ({id}) غير موجود (Student not found)."
                });
            }

            var emailNormalized = dto.Email.Trim().ToLower();

            // فحص تضارب البريد مع طالب آخر
            if (emailNormalized != student.Email.ToLower())
            {
                var emailConflict = await _context.Students.AnyAsync(s => s.Id != id && s.Email.ToLower() == emailNormalized);
                if (emailConflict)
                {
                    return StatusCode(StatusCodes.Status409Conflict, new
                    {
                        statusCode = 409,
                        message = "البريد الإلكتروني الجديد مستخدم بالفعل من قبل طالب آخر (Email already in use by another student)."
                    });
                }
            }

            student.FullName = dto.FullName.Trim();
            student.Email = emailNormalized;
            student.Department = dto.Department.Trim();
            student.GPA = dto.GPA;
            if (dto.EnrollmentDate.HasValue)
            {
                student.EnrollmentDate = dto.EnrollmentDate.Value;
            }

            await _context.SaveChangesAsync();

            _logger.LogInformation("Student {Id} updated successfully.", student.Id);

            var responseDto = new StudentResponseDto
            {
                Id = student.Id,
                FullName = student.FullName,
                Email = student.Email,
                Department = student.Department,
                GPA = student.GPA,
                EnrollmentDate = student.EnrollmentDate,
                CreatedAt = student.CreatedAt
            };

            return Ok(responseDto);
        }

        /// <summary>
        /// حذف طالب بواسطة المعرف
        /// </summary>
        /// <param name="id">معرف الطالب</param>
        /// <response code="204">تم حذف الطالب بنجاح</response>
        /// <response code="401">غير مصرح</response>
        /// <response code="404">الطالب غير موجود</response>
        [HttpDelete("{id:int}")]
        [ProducesResponseType(StatusCodes.Status204NoContent)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> DeleteStudent(int id)
        {
            var student = await _context.Students.FindAsync(id);
            if (student == null)
            {
                return NotFound(new
                {
                    statusCode = 404,
                    message = $"الطالب ذو المعرف ({id}) غير موجود (Student not found)."
                });
            }

            _context.Students.Remove(student);
            await _context.SaveChangesAsync();

            _logger.LogInformation("Student {Id} deleted successfully.", id);

            return NoContent();
        }
    }
}
