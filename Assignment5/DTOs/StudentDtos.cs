using System.ComponentModel.DataAnnotations;

namespace StudentManagementApi.DTOs
{
    public class CreateStudentDto
    {
        [Required(ErrorMessage = "الاسم الكامل مطلوب")]
        [StringLength(100, MinimumLength = 3, ErrorMessage = "يجب أن يتراوح طول الاسم الكامل بين 3 و 100 حرف")]
        public string FullName { get; set; } = string.Empty;

        [Required(ErrorMessage = "البريد الإلكتروني مطلوب")]
        [EmailAddress(ErrorMessage = "صيغة البريد الإلكتروني غير صحيحة")]
        public string Email { get; set; } = string.Empty;

        [Required(ErrorMessage = "القسم / التخصص مطلوب")]
        [MaxLength(100)]
        public string Department { get; set; } = string.Empty;

        [Range(0.0, 4.0, ErrorMessage = "يجب أن يكون المعدل التراكمي (GPA) بين 0.0 و 4.0")]
        public double GPA { get; set; }

        public DateTime? EnrollmentDate { get; set; }
    }

    public class UpdateStudentDto
    {
        [Required(ErrorMessage = "الاسم الكامل مطلوب")]
        [StringLength(100, MinimumLength = 3, ErrorMessage = "يجب أن يتراوح طول الاسم الكامل بين 3 و 100 حرف")]
        public string FullName { get; set; } = string.Empty;

        [Required(ErrorMessage = "البريد الإلكتروني مطلوب")]
        [EmailAddress(ErrorMessage = "صيغة البريد الإلكتروني غير صحيحة")]
        public string Email { get; set; } = string.Empty;

        [Required(ErrorMessage = "القسم / التخصص مطلوب")]
        [MaxLength(100)]
        public string Department { get; set; } = string.Empty;

        [Range(0.0, 4.0, ErrorMessage = "يجب أن يكون المعدل التراكمي (GPA) بين 0.0 و 4.0")]
        public double GPA { get; set; }

        public DateTime? EnrollmentDate { get; set; }
    }

    public class StudentResponseDto
    {
        public int Id { get; set; }
        public string FullName { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string Department { get; set; } = string.Empty;
        public double GPA { get; set; }
        public DateTime EnrollmentDate { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    public class PaginatedResult<T>
    {
        public IEnumerable<T> Items { get; set; } = new List<T>();
        public int TotalCount { get; set; }
        public int Page { get; set; }
        public int PageSize { get; set; }
        public int TotalPages => (int)Math.Ceiling((double)TotalCount / (PageSize > 0 ? PageSize : 10));
        public bool HasNextPage => Page < TotalPages;
        public bool HasPreviousPage => Page > 1;
    }
}
