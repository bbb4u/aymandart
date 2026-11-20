using System.Reflection;
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using StudentManagementApi.Data;
using StudentManagementApi.Services;

var builder = WebApplication.CreateBuilder(args);

// 1. تسجيل خدمات المتحكمات (Controllers)
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();

// 2. إعداد قاعدة البيانات (Entity Framework Core مع SQLite)
var connectionString = builder.Configuration.GetConnectionString("DefaultConnection") 
                       ?? "Data Source=student_management.db";
builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseSqlite(connectionString));

// 3. حقن التبعيات للخدمات (Dependency Injection)
builder.Services.AddScoped<IPasswordHasherService, PasswordHasherService>();
builder.Services.AddScoped<ITokenService, TokenService>();

// 4. إعداد مصادقة JWT (JWT Authentication)
var jwtKey = builder.Configuration["Jwt:Key"] 
             ?? "SecretKeyForJwtAuthenticationStudentManagementApi2026!#$@*SecureKeyWithSufficientLength";
var issuer = builder.Configuration["Jwt:Issuer"] ?? "StudentManagementApi";
var audience = builder.Configuration["Jwt:Audience"] ?? "StudentManagementApiUsers";

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.RequireHttpsMetadata = false; // يدعم بيئات الاستضافة المختلفة
    options.SaveToken = true;
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer = true,
        ValidateAudience = true,
        ValidateLifetime = true,
        ValidateIssuerSigningKey = true,
        ValidIssuer = issuer,
        ValidAudience = audience,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),
        ClockSkew = TimeSpan.Zero
    };
});

builder.Services.AddAuthorization();

// 5. إعداد CORS للسماح بالاتصال من أي واجهة أمامية أو أدوات فحص
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

// 6. إعداد Swagger وتفعيل زر القفل للتوكن (Authorize JWT Bearer)
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "Student Management Web API",
        Version = "v1",
        Description = "ASP.NET Core 8 Web API مع نظام مصادقة JWT وعمليات CRUD متكاملة وإدارة الطلاب.",
        Contact = new OpenApiContact
        {
            Name = "Student API Project",
            Email = "ayman@example.com"
        }
    });

    // تعريف مخطط أمان Bearer JWT
    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Description = "أدخل رمز JWT هنا. الصيغة المقبولة: 'Bearer {your_token}'",
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.Http,
        Scheme = "Bearer",
        BearerFormat = "JWT"
    });

    // تطبيق متطلبات الأمان لجميع العمليات المحمية
    c.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });

    // تضمين تعليقات توثيق XML إن وُجدت
    var xmlFile = $"{Assembly.GetExecutingAssembly().GetName().Name}.xml";
    var xmlPath = Path.Combine(AppContext.BaseDirectory, xmlFile);
    if (File.Exists(xmlPath))
    {
        c.IncludeXmlComments(xmlPath);
    }
});

var app = builder.Build();

// 7. التأكد من إنشاء وتجهيز قاعدة البيانات والبيانات الأولية تلقائياً عند الإقلاع
using (var scope = app.Services.CreateScope())
{
    var dbContext = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
    dbContext.Database.EnsureCreated();
}

// 8. إتاحة واجهة Swagger دائماً في التطوير والاستضافة الحية (Root URL)
app.UseSwagger();
app.UseSwaggerUI(c =>
{
    c.SwaggerEndpoint("/swagger/v1/swagger.json", "Student Management Web API v1");
    c.RoutePrefix = string.Empty; // يجعل Swagger يفتح في الرابط الرئيسي مباشرة https://your-site/
    c.DocumentTitle = "Student Management Web API - Documentation";
});

// 9. خط سير معالجة الطلبات (Middleware Pipeline)
app.UseRouting();

app.UseCors("AllowAll");

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();
