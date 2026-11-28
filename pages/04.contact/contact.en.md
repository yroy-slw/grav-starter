---
title: Contact
menu: Contact
slug: contact
intro: 'A question? Write to us and we will get back to you shortly.'
offices:
  - name: City
    address: "Example Street 1\n1000 City"
    phone: '+41 00 000 00 00'
form:
  name: contact
  classes: form
  fields:
    name:
      id: contact-name
      type: text
      label: THEME_STARTER.FORM.NAME
      autocomplete: name
      validate:
        required: true
        max: 120
    email:
      id: contact-email
      type: email
      label: THEME_STARTER.FORM.EMAIL
      autocomplete: email
      validate:
        required: true
    phone:
      id: contact-phone
      type: tel
      label: THEME_STARTER.FORM.PHONE
      autocomplete: tel
    message:
      id: contact-message
      type: textarea
      label: THEME_STARTER.FORM.MESSAGE
      rows: 6
      validate:
        required: true
        max: 5000
    consent:
      id: contact-consent
      type: checkbox
      display_label: false
      label: THEME_STARTER.FORM.CONSENT
      validate:
        required: true
    website:
      type: honeypot
    captcha:
      type: cap
  buttons:
    submit:
      type: submit
      value: THEME_STARTER.FORM.SEND
  process:
    - captcha: true
    - save:
        fileprefix: contact-
        dateformat: Ymd-His-u
        extension: txt
        body: "{% include 'forms/data.txt.twig' %}"
    - email:
        subject: "[{{ site.title|e }}] {{ 'THEME_STARTER.FORM.SUBJECT'|t }} : {{ form.value.name|e }}"
        reply_to: '{{ form.value.email }}'
        body: "{% include 'forms/data.html.twig' %}"
    - message: THEME_STARTER.FORM.SUCCESS
    - reset: true
---
