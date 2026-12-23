package training.springmvc.crud.controller;

import training.springmvc.crud.model.Person;

import java.sql.Date;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

/**
 * What personEdit.jsp posts to save.html. Request parameters are bound to
 * this object instead of the {@link Person} entity, so only these four fields
 * can be set from a request (Sonar java:S4684, mass assignment).
 */
public class PersonForm {

    private static final DateTimeFormatter DOB_FORMAT = DateTimeFormatter.ofPattern("dd-MM-yyyy");

    private Long id;
    private String name;
    private Character gender;
    private Date dob;

    public void setId(Long id) {
        this.id = id;
    }

    public void setName(String name) {
        this.name = name;
    }

    public void setGender(Character gender) {
        this.gender = gender;
    }

    // The form submits the date as "dd-MM-yyyy". An unparseable or empty date
    // fails binding, which Spring MVC answers with 400.
    public void setDob(String dob) {
        this.dob = Date.valueOf(LocalDate.parse(dob, DOB_FORMAT));
    }

    public Person toPerson() {
        Person person = new Person();
        person.setId(id);
        person.setName(name);
        person.setGender(gender);
        person.setDob(dob);
        return person;
    }
}
