<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Enrollment Management</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand" href="#">Student Management System</a>
        <div class="navbar-nav">
            <a class="nav-link" href="/students">Students</a>
            <a class="nav-link" href="/courses">Courses</a>
            <a class="nav-link active" href="/enrollments">Enrollments</a>
        </div>
    </div>
</nav>

<div class="container mt-5">
    <h2 class="mb-4">Enrollment Management</h2>
    
    <!-- Messages -->
    <div id="successMessage" class="alert alert-success" style="display: none;"></div>
    <div id="errorMessage" class="alert alert-danger" style="display: none;"></div>
    <div id="loading" class="alert alert-info" style="display: none;">Loading...</div>
    
    <!-- Enroll Student Form -->
    <div class="card mb-4">
        <div class="card-header">
            <h4>Enroll Student in Course</h4>
        </div>
        <div class="card-body">
            <form id="enrollForm">
                <div class="row">
                    <div class="col-md-4">
                        <label>Select Student</label>
                        <select id="studentId" class="form-select" required>
                            <option value="">-- Select Student --</option>
                        </select>
                        <small id="studentStatus" class="text-muted"></small>
                    </div>
                    <div class="col-md-4">
                        <label>Select Course</label>
                        <select id="courseId" class="form-select" required>
                            <option value="">-- Select Course --</option>
                        </select>
                        <small id="courseStatus" class="text-muted"></small>
                    </div>
                    <div class="col-md-4">
                        <label>Enrollment Date</label>
                        <input type="date" id="enrollmentDate" class="form-control" required>
                    </div>
                </div>
                <button type="submit" class="btn btn-primary mt-3">Enroll Student</button>
                <button type="reset" class="btn btn-secondary mt-3">Clear</button>
            </form>
        </div>
    </div>
    
    <!-- Enrollments Table -->
    <div class="card">
        <div class="card-header">
            <h4>All Enrollments</h4>
        </div>
        <div class="card-body">
            <table class="table table-striped table-bordered">
                <thead class="table-dark">
                    <tr>
                        <th>ID</th>
                        <th>Student Name</th>
                        <th>Student Email</th>
                        <th>Course Name</th>
                        <th>Credits</th>
                        <th>Enrollment Date</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="enrollmentsTable">
                    <tr>
                        <td colspan="7" class="text-center">Loading enrollments...</td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script>
    const ENROLLMENT_API = 'http://localhost:8080/api/enrollments';
    const STUDENT_API = 'http://localhost:8080/api/students';
    const COURSE_API = 'http://localhost:8080/api/courses';
    
    // Show/Hide Messages
    function showMessage(type, message) {
        const successDiv = document.getElementById('successMessage');
        const errorDiv = document.getElementById('errorMessage');
        
        if (type === 'success') {
            successDiv.textContent = message;
            successDiv.style.display = 'block';
            errorDiv.style.display = 'none';
            setTimeout(() => successDiv.style.display = 'none', 3000);
        } else {
            errorDiv.textContent = message;
            errorDiv.style.display = 'block';
            successDiv.style.display = 'none';
            setTimeout(() => errorDiv.style.display = 'none', 5000);
        }
    }
    
    function showLoading(show) {
        document.getElementById('loading').style.display = show ? 'block' : 'none';
    }
    
    // Load students for dropdown
    async function loadStudents() {
        const statusEl = document.getElementById('studentStatus');
        const select = document.getElementById('studentId');
        
        statusEl.textContent = 'Loading students...';
        statusEl.className = 'text-info';
        
        try {
            console.log('Fetching students from:', STUDENT_API);
            const response = await fetch(STUDENT_API);
            
            console.log('Student API response status:', response.status);
            
            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }
            
            const students = await response.json();
            console.log('Students loaded:', students);
            console.log('Number of students:', students.length);
            
            // Clear existing options except the first one
            select.innerHTML = '<option value="">-- Select Student --</option>';
            
            if (!students || students.length === 0) {
                statusEl.textContent = 'No students found. Please add students first.';
                statusEl.className = 'text-warning';
                console.warn('No students in database');
                return;
            }
            
            // Add each student as an option
            students.forEach((student, index) => {
                console.log(`Adding student ${index}:`, student);
                const option = document.createElement('option');
                option.value = student.id;
                option.textContent = `${student.firstName} ${student.lastName}`;
                select.appendChild(option);
            });
            
            statusEl.textContent = `${students.length} student(s) loaded`;
            statusEl.className = 'text-success';
            
            // Verify options were added
            console.log('Select element now has', select.options.length, 'options');
            console.log('Options:', Array.from(select.options).map(opt => opt.textContent));
            
        } catch (error) {
            console.error('Error loading students:', error);
            statusEl.textContent = `Error: ${error.message}`;
            statusEl.className = 'text-danger';
            showMessage('error', 'Failed to load students. Check console for details.');
        }
    }
    
    // Load courses for dropdown
    async function loadCourses() {
        const statusEl = document.getElementById('courseStatus');
        const select = document.getElementById('courseId');
        
        statusEl.textContent = 'Loading courses...';
        statusEl.className = 'text-info';
        
        try {
            console.log('Fetching courses from:', COURSE_API);
            const response = await fetch(COURSE_API);
            
            console.log('Course API response status:', response.status);
            
            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }
            
            const courses = await response.json();
            console.log('Courses loaded:', courses);
            console.log('Number of courses:', courses.length);
            
            // Clear existing options except the first one
            select.innerHTML = '<option value="">-- Select Course --</option>';
            
            if (!courses || courses.length === 0) {
                statusEl.textContent = 'No courses found. Please add courses first.';
                statusEl.className = 'text-warning';
                console.warn('No courses in database');
                return;
            }
            
            // Add each course as an option
            courses.forEach((course, index) => {
                console.log(`Adding course ${index}:`, course);
                const option = document.createElement('option');
                option.value = course.id;
                option.textContent = `${course.name} (${course.credits} credits)`;
                select.appendChild(option);
            });
            
            statusEl.textContent = `${courses.length} course(s) loaded`;
            statusEl.className = 'text-success';
            
            // Verify options were added
            console.log('Select element now has', select.options.length, 'options');
            console.log('Options:', Array.from(select.options).map(opt => opt.textContent));
            
        } catch (error) {
            console.error('Error loading courses:', error);
            statusEl.textContent = `Error: ${error.message}`;
            statusEl.className = 'text-danger';
            showMessage('error', 'Failed to load courses. Check console for details.');
        }
    }
    
    // Load all enrollments
    async function loadEnrollments() {
        showLoading(true);
        try {
            console.log('Fetching enrollments from:', ENROLLMENT_API);
            const response = await fetch(ENROLLMENT_API);
            
            console.log('Enrollment API response status:', response.status);
            
            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }
            
            const enrollments = await response.json();
            console.log('Enrollments loaded:', enrollments);
            
            const tableBody = document.getElementById('enrollmentsTable');
            
            if (enrollments.length === 0) {
                tableBody.innerHTML = '<tr><td colspan="7" class="text-center">No enrollments found</td></tr>';
            } else {
                tableBody.innerHTML = '';
                enrollments.forEach(enrollment => {
                    const studentName = `${enrollment.student.firstName} ${enrollment.student.lastName}`;
                    const studentEmail = enrollment.student.email;
                    const courseName = enrollment.course.name;
                    const credits = enrollment.course.credits;
                    const date = enrollment.enrollmentDate;
                    
                    const row = document.createElement('tr');
                    row.innerHTML = `
                        <td>${enrollment.id}</td>
                        <td>${studentName}</td>
                        <td>${studentEmail}</td>
                        <td>${courseName}</td>
                        <td>${credits}</td>
                        <td>${date}</td>
                        <td>
                            <button onclick="deleteEnrollment(${enrollment.id})" 
                                    class="btn btn-danger btn-sm">Unenroll</button>
                        </td>
                    `;
                    tableBody.appendChild(row);
                });
            }
        } catch (error) {
            console.error('Error loading enrollments:', error);
            showMessage('error', 'Failed to load enrollments: ' + error.message);
            document.getElementById('enrollmentsTable').innerHTML = 
                '<tr><td colspan="7" class="text-center text-danger">Error loading enrollments</td></tr>';
        } finally {
            showLoading(false);
        }
    }
    
    // Enroll student
    document.getElementById('enrollForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        
        const studentId = document.getElementById('studentId').value;
        const courseId = document.getElementById('courseId').value;
        const enrollmentDate = document.getElementById('enrollmentDate').value;
        
        if (!studentId || !courseId) {
            showMessage('error', 'Please select both student and course');
            return;
        }
        
        const enrollment = {
            student: {
                id: parseInt(studentId)
            },
            course: {
                id: parseInt(courseId)
            },
            enrollmentDate: enrollmentDate
        };
        
        console.log('Enrolling student:', enrollment);
        
        showLoading(true);
        try {
            const response = await fetch(ENROLLMENT_API, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(enrollment)
            });
            
            console.log('Enrollment response status:', response.status);
            
            if (!response.ok) {
                const errorData = await response.json();
                throw new Error(errorData.message || 'Failed to enroll student');
            }
            
            showMessage('success', 'Student enrolled successfully!');
            document.getElementById('enrollForm').reset();
            document.getElementById('enrollmentDate').valueAsDate = new Date();
            loadEnrollments();
        } catch (error) {
            console.error('Error enrolling student:', error);
            showMessage('error', 'Failed to enroll student: ' + error.message);
        } finally {
            showLoading(false);
        }
    });
    
    // Delete enrollment (unenroll)
    async function deleteEnrollment(id) {
        if (!confirm('Are you sure you want to unenroll this student?')) {
            return;
        }
        
        console.log('Deleting enrollment:', id);
        
        showLoading(true);
        try {
            const response = await fetch(`${ENROLLMENT_API}/${id}`, {
                method: 'DELETE'
            });
            
            console.log('Delete response status:', response.status);
            
            if (!response.ok) {
                throw new Error('Failed to unenroll student');
            }
            
            showMessage('success', 'Student unenrolled successfully!');
            loadEnrollments();
        } catch (error) {
            console.error('Error unenrolling student:', error);
            showMessage('error', 'Failed to unenroll student: ' + error.message);
        } finally {
            showLoading(false);
        }
    }
    
    // Initialize page
    function initializePage() {
        console.log('=== PAGE INITIALIZATION START ===');
        
        // Set today's date as default
        document.getElementById('enrollmentDate').valueAsDate = new Date();
        
        // Verify elements exist
        console.log('Student select element:', document.getElementById('studentId'));
        console.log('Course select element:', document.getElementById('courseId'));
        
        // Load all data
        console.log('Starting data fetch...');
        loadStudents();
        loadCourses();
        loadEnrollments();
        
        console.log('=== PAGE INITIALIZATION COMPLETE ===');
    }
    
    // Use DOMContentLoaded instead of window.onload for faster execution
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initializePage);
    } else {
        // Document already loaded
        initializePage();
    }
</script>
</body>
</html>