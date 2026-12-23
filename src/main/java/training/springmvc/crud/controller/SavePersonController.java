/*
 * To change this template, choose Tools | Templates
 * and open the template in the editor.
 */

package training.springmvc.crud.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import training.springmvc.crud.model.Person;
import training.springmvc.crud.service.PersonService;

/**
 * @author henri
 */
@Controller
public class SavePersonController {

    private PersonService personService;

    public void setPersonService(PersonService personService) {
        this.personService = personService;
    }

    @GetMapping("add.html")
    public String addForm() {
        return "personEdit";
    }

    @PostMapping("save.html")
    public String handleRequest(@ModelAttribute PersonForm form, Model model) {
        Person person = form.toPerson();
        personService.savePerson(person);

        model.addAttribute("title", "Update Person");
        model.addAttribute("person", person);
        return "personEdit";
    }

}
