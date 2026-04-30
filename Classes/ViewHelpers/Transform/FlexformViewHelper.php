<?php
declare(strict_types=1);

/*
 * This file is part of the composer package buepro/typo3-pvh.
 *
 * For the full copyright and license information, please read the
 * LICENSE file that was distributed with this source code.
 */

namespace Buepro\Pvh\ViewHelpers\Transform;

use TYPO3\CMS\Core\Configuration\FlexForm\FlexFormTools;
use TYPO3Fluid\Fluid\Core\ViewHelper\AbstractViewHelper;

/**
 * Transforms flexform data to an array.
 *
 *  Usage:
 *     {pvh:transform.flexform(data: pi_flexform, as: 'pi_flexform_transformed')}
 */
class FlexformViewHelper extends AbstractViewHelper
{
    /**
     * @var bool|null
     */
    protected $escapeChildren = false;

    /**
     * @var bool
     */
    protected $escapeOutput = false;

    public function __construct(
        private FlexFormTools $flexFormTools
    ) {
    }

    /**
     * @return void
     */
    public function initializeArguments(): void
    {
        $this->registerArgument(
            'data',
            'string|array',
            'The flexform data',
            true
        );
        $this->registerArgument(
            'as',
            'string',
            'Template variable name to assign; if not specified the ViewHelper returns the variable instead.'
        );
    }

    /**
     * @return array|mixed|string
     */
    public function render()
    {
        /** @var array{data: string, as: string} $arguments */
        $arguments = $this->arguments;
        $flexFormArray = $arguments['data'];
        if (is_string($arguments['data'])) {
            $flexFormArray = $this->flexFormTools->convertFlexFormContentToArray($arguments['data']);
        }
        if (!empty($arguments['as']) && !is_null($this->renderingContext)) {
            $variableProvider = $this->renderingContext->getVariableProvider();
            $variableProvider->add($arguments['as'], $flexFormArray);
            return '';
        }
        return $flexFormArray;
    }
}
