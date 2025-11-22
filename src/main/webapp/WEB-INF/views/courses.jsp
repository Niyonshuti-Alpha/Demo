<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Course Management</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand" href="#">Student Management System</a>
        <div class="navbar-nav">
            <a class="nav-link" href="/students">Students</a>
            <a class="nav-link active" href="/courses">Courses</a>
            <a class="nav-link" href="/enrollments">Enrollments</a>
        </div>
    </div>
</nav>

<div class="container mt-5">
    <h2 class="mb-4">Course Management</h2>
    
    <!-- Messages -->
    <div id="successMessage" class="alert alert-success" style="display: none;"></div>
    <div id="errorMessage" class="alert alert-danger" style="display: none;"></div>
    <div id="loading" class="alert alert-info" style="display: none;">Loading...</div>
    
    <!-- Add Course Form -->
    <div class="card mb-4">
        <div class="card-header">
            <h4>Add New Course</h4>
        </div>
        <div class="card-body">
            <form id="addCourseForm">
                <div class="row">
                    <div class="col-md-4">
                        <input type="text" id="name" class="form-control" placeholder="Course Name" required>
                    </div>
                    <div class="col-md-4">
                        <input type="number" id="credits" class="form-control" placeholder="Credits" required>
                    </div>
                    <div class="col-md-4">
                        <input type="text" id="description" class="form-control" placeholder="Description">
                    </div>
                </div>
                <button type="submit" class="btn btn-primary mt-3">Add Course</button>
                <button type="reset" class="btn btn-secondary mt-3">Clear</button>
            </form>
        </div>
    </div>
    
    <!-- Edit Course Modal -->
    <div id="editModal" class="card mb-4" style="display: none;">
        <div class="card-header bg-warning">
            <h4>Edit Course</h4>
        </div>
        <div class="card-body">
            <form id="editCourseForm">
                <input type="hidden" id="editId">
                <div class="row">
                    <div class="col-md-4">
                        <input type="text" id="editName" class="form-control" placeholder="Course Name" required>
                    </div>
                    <div class="col-md-4">
                        <input type="number" id="editCredits" class="form-control" placeholder="Credits" required>
                    </div>
                    <div class="col-md-4">
                        <input type="text" id="editDescription" class="form-control" placeholder="Description">
                    </div>
                </div>
                <button type="submit" class="btn btn-success mt-3">Update Course</button>
                <button type="button" class="btn btn-secondary mt-3" onclick="cancelEdit()">Cancel</button>
            </form>
        </div>
    </div>
    
    <!-- Courses Table -->
    <div class="card">
        <div class="card-header">
            <h4>All Courses</h4>
        </div>
        <div class="card-body">
            <table class="table table-striped table-bordered">
                <thead class="table-dark">
                    <tr>
                        <th>ID</th>
                        <th>Name</th>
                        <th>Credits</th>
                        <th>Description</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="coursesTable">
                    <tr>
                        <td colspan="5" class="text-center">Loading courses...</td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script>
    const API_URL = 'http://localhost:8080/api/courses';
    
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
    
    // Load all courses
    async function loadCourses() {
        showLoading(true);
        try {
            const response = await fetch(API_URL);
            
            if (!response.ok) {
                throw new Error('Failed to fetch courses');
            }
            
            const courses = await response.json();
            const tableBody = document.getElementById('coursesTable');
            
            if (courses.length === 0) {
                tableBody.innerHTML = '<tr><td colspan="5" class="text-center">No courses found</td></tr>';
            } else {
                tableBody.innerHTML = '';
                courses.forEach(course => {
                    const row = document.createElement('tr');
                    
                    // Create and append ID cell
                    const idCell = document.createElement('td');
                    idCell.textContent = course.id || '';
                    row.appendChild(idCell);
                    
                    // Create and append Name cell
                    const nameCell = document.createElement('td');
                    nameCell.textContent = course.name || '';
                    row.appendChild(nameCell);
                    
                    // Create and append Credits cell
                    const creditsCell = document.createElement('td');
                    creditsCell.textContent = course.credits || '';
                    row.appendChild(creditsCell);
                    
                    // Create and append Description cell
                    const descCell = document.createElement('td');
                    descCell.textContent = course.description || 'N/A';
                    row.appendChild(descCell);
                    
                    // Create and append Actions cell
                    const actionsCell = document.createElement('td');
                    
                    const editBtn = document.createElement('button');
                    editBtn.className = 'btn btn-warning btn-sm';
                    editBtn.textContent = 'Edit';
                    editBtn.addEventListener('click', () => {
                        editCourse(course.id, course.name, course.credits, course.description);
                    });
                    
                    const deleteBtn = document.createElement('button');
                    deleteBtn.className = 'btn btn-danger btn-sm';
                    deleteBtn.textContent = 'Delete';
                    deleteBtn.addEventListener('click', () => {
                        deleteCourse(course.id);
                    });
                    
                    actionsCell.appendChild(editBtn);
                    actionsCell.appendChild(document.createTextNode(' '));
                    actionsCell.appendChild(deleteBtn);
                    row.appendChild(actionsCell);
                    
                    tableBody.appendChild(row);
                });
            }
        } catch (error) {
            console.error('Error loading courses:', error);
            showMessage('error', 'Failed to load courses: ' + error.message);
            document.getElementById('coursesTable').innerHTML = 
                '<tr><td colspan="5" class="text-center text-danger">Error loading courses</td></tr>';
        } finally {
            showLoading(false);
        }
    }
    
    // Add new course
    document.getElementById('addCourseForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        
        const course = {
            name: document.getElementById('name').value.trim(),
            credits: parseInt(document.getElementById('credits').value),
            description: document.getElementById('description').value.trim()
        };
        
        // Validation
        if (!course.name) {
            showMessage('error', 'Course name is required');
            return;
        }
        
        if (isNaN(course.credits) || course.credits <= 0) {
            showMessage('error', 'Please enter valid credits');
            return;
        }
        
        showLoading(true);
        try {
            const response = await fetch(API_URL, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(course)
            });
            
            if (!response.ok) {
                const errorData = await response.json().catch(() => ({}));
                throw new Error(errorData.message || 'Failed to add course');
            }
            
            showMessage('success', 'Course added successfully!');
            document.getElementById('addCourseForm').reset();
            loadCourses();
        } catch (error) {
            console.error('Error adding course:', error);
            showMessage('error', 'Failed to add course: ' + error.message);
        } finally {
            showLoading(false);
        }
    });
    
    // Show edit form
    function editCourse(id, name, credits, description) {
        document.getElementById('editId').value = id || '';
        document.getElementById('editName').value = name || '';
        document.getElementById('editCredits').value = credits || '';
        document.getElementById('editDescription').value = description || '';
        document.getElementById('editModal').style.display = 'block';
        document.getElementById('editModal').scrollIntoView({ behavior: 'smooth' });
    }
    
    // Cancel edit
    function cancelEdit() {
        document.getElementById('editModal').style.display = 'none';
        document.getElementById('editCourseForm').reset();
    }
    
    // Update course
    document.getElementById('editCourseForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        
        const id = document.getElementById('editId').value;
        const course = {
            name: document.getElementById('editName').value.trim(),
            credits: parseInt(document.getElementById('editCredits').value),
            description: document.getElementById('editDescription').value.trim()
        };
        
        // Validation
        if (!course.name) {
            showMessage('error', 'Course name is required');
            return;
        }
        
        if (isNaN(course.credits) || course.credits <= 0) {
            showMessage('error', 'Please enter valid credits');
            return;
        }
        
        showLoading(true);
        try {
            const response = await fetch(`${API_URL}/${id}`, {
                method: 'PUT',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(course)
            });
            
            if (!response.ok) {
                const errorData = await response.json().catch(() => ({}));
                throw new Error(errorData.message || 'Failed to update course');
            }
            
            showMessage('success', 'Course updated successfully!');
            cancelEdit();
            loadCourses();
        } catch (error) {
            console.error('Error updating course:', error);
            showMessage('error', 'Failed to update course: ' + error.message);
        } finally {
            showLoading(false);
        }
    });
    
    // Delete course
    async function deleteCourse(id) {
        if (!confirm('Are you sure you want to delete this course?')) {
            return;
        }
        
        showLoading(true);
        try {
            const response = await fetch(`${API_URL}/${id}`, {
                method: 'DELETE'
            });
            
            if (!response.ok) {
                throw new Error('Failed to delete course');
            }
            
            showMessage('success', 'Course deleted successfully!');
            loadCourses();
        } catch (error) {
            console.error('Error deleting course:', error);
            showMessage('error', 'Failed to delete course: ' + error.message);
        } finally {
            showLoading(false);
        }
    }
    
    // Load courses when page loads
    window.onload = loadCourses;
</script>
</body>
</html>