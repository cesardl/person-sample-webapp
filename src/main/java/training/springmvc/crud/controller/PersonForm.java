package training.springmvc.crud.controller;

import training.springmvc.crud.model.Person;

import java.sql.Date;
import java.text.ParseException;
import java.text.SimpleDateFormat;

/**
 * What personEdit.jsp posts to save.html. Request parameters are bound to
 * this object instead of the {@link Person} entity, so only these four fields
 * can be set from a request (Sonar java:S4684, mass assignment).
 */
public class PersonForm {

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

    // The form submits the date under the field name "dob_" (the calendar
    // widget in script/calendar.js looks fields up by name) as "dd-MM-yyyy";
    // Spring's binder matches it to this setter by name. An unparseable or
    // empty date fails binding, which Spring MVC answers with 400.
    public void setDob_(String dob_) throws ParseException {
        this.dob = new Date(new SimpleDateFormat("dd-MM-yyyy").parse(dob_).getTime());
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
