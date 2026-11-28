<?php
namespace Grav\Theme;

use Grav\Common\Theme;

class Starter extends Theme
{
    public static function getSubscribedEvents(): array
    {
        return [
            'onTwigSiteVariables' => ['onTwigSiteVariables', 0],
        ];
    }

    /**
     * Rend la page cachée /options (dans la langue active) disponible partout :
     * {{ options.contact.email }}, {% for link in options.social %}...
     */
    public function onTwigSiteVariables(): void
    {
        if ($this->isAdmin()) {
            return;
        }

        $page = $this->grav['pages']->find('/options');
        $this->grav['twig']->twig_vars['options'] = $page ? (array) $page->header() : [];
    }
}
