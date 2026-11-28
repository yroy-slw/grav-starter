<?php
namespace Grav\Theme;

use Grav\Common\Theme;
use RocketTheme\Toolbox\Event\Event;

class Starter extends Theme
{
    public static function getSubscribedEvents(): array
    {
        return [
            'onTwigSiteVariables' => ['onTwigSiteVariables', 0],
            'onApiSidebarItems'   => ['onApiSidebarItems', 0],
        ];
    }

    /**
     * Rend les pages cachées /options et /menus (dans la langue active) disponibles partout :
     * {{ options.contact.email }}, {{ options.menus.main }}...
     */
    public function onTwigSiteVariables(): void
    {
        if ($this->isAdmin()) {
            return;
        }

        $pages = $this->grav['pages'];
        $options = ($page = $pages->find('/options')) ? (array) $page->header() : [];
        $menus = ($page = $pages->find('/menus')) ? (array) $page->header() : [];
        $options['menus'] = $menus['menus'] ?? [];

        $this->grav['twig']->twig_vars['options'] = $options;
    }

    /**
     * Ajoute « Menus » et « Options du site » au premier niveau de la barre latérale de l'admin.
     */
    public function onApiSidebarItems(Event $event): void
    {
        $items = $event['items'];
        $items[] = [
            'id'        => 'site-menus',
            'plugin'    => 'starter',
            'label'     => 'Menus',
            'icon'      => 'fa-bars',
            'route'     => '/pages/edit/menus',
            'priority'  => 90,
            'authorize' => ['api.pages.write', 'api.super'],
        ];
        $items[] = [
            'id'        => 'site-options',
            'plugin'    => 'starter',
            'label'     => 'Options du site',
            'icon'      => 'fa-sliders',
            'route'     => '/pages/edit/options',
            'priority'  => 89,
            'authorize' => ['api.pages.write', 'api.super'],
        ];
        $event['items'] = $items;
    }
}
