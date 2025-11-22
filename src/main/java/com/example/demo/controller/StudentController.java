package com.example.demo.controller;

import com.example.demo.model.Student;
import com.example.demo.service.StudentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;

@Controller
public class StudentController {

    @Autowired
    private StudentService studentService;

    // ==================== VIEW ENDPOINTS ====================
    
    @GetMapping("/")
    public String home() {
        return "redirect:/students/view";
    }

    @GetMapping("/students/view")
    public String viewStudents(Model model) {
        return "students";
    }

    // ==================== REST API ENDPOINTS ====================
    
    @GetMapping("/api/students")
    @ResponseBody
    public List<Student> getAllStudents() {
        System.out.println("GET /api/students called");
        List<Student> students = studentService.getAllStudents();
        System.out.println("Returning " + students.size() + " students");
        return students;
    }

    @GetMapping("/api/students/{id}")
    @ResponseBody
    public Student getStudentById(@PathVariable Long id) {
        System.out.println("GET /api/students/" + id + " called");
        Optional<Student> student = studentService.getStudentById(id);
        return student.orElse(null);
    }

    @PostMapping("/api/students")
    @ResponseBody
    public Student createStudent(@RequestBody Student student) {
        System.out.println("POST /api/students called with: " + student);
        student.setId(null);
        Student saved = studentService.saveStudent(student);
        System.out.println("Saved student: " + saved);
        return saved;
    }

    @PutMapping("/api/students/{id}")
    @ResponseBody
    public Student updateStudent(@PathVariable Long id, @RequestBody Student student) {
        System.out.println("PUT /api/students/" + id + " called");
        student.setId(id);
        return studentService.saveStudent(student);
    }

    @DeleteMapping("/api/students/{id}")
    @ResponseBody
    public void deleteStudent(@PathVariable Long id) {
        System.out.println("DELETE /api/students/" + id + " called");
        studentService.deleteStudent(id);
    }
}