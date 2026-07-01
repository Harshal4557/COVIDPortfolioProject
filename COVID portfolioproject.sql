select * from PortfolioProject ..CovidDeaths
where continent is null
order by  3,4

--select * from PortfolioProject ..CovidVaccinations
--order by  3,4

--select the data what we are using
select Location ,date, total_cases,new_cases,total_deaths,population 
from PortfolioProject ..CovidDeaths
where location like '%India%'

order by 1,2

--Looking at Total Cases vs Total Deaths
--shows likehood of dying contracrt covid in your country
select Location ,date, total_cases,total_deaths,(total_deaths/total_cases)*100 as Death_Percentage 
from PortfolioProject ..CovidDeaths
where location like '%India%'
order by 1,2

--looking at total cases vs population
select Location ,date, population,total_cases,(total_cases/population)*100 as Percentage_population_infected 
from PortfolioProject ..CovidDeaths
where location like '%India%'
order by 1,2

--loooking at countries with highest infection rate compared to population 
select Location , population,max(total_cases) as Higes_infection ,max((total_cases/population))*100 as Percentage_population_infected  
from PortfolioProject ..CovidDeaths
group by Location , population
order by Percentage_population_infected desc 

--showing country highest death count per  population
select Location  ,MAX(cast(total_deaths as bigint)) as TotalDeathCount
from PortfolioProject ..CovidDeaths
where continent is  not null
group by Location 
order by TotalDeathCount desc 

 --Lets breaks thigs down by continent
 select continent  ,MAX(cast(total_deaths as bigint)) as TotalDeathCount
from PortfolioProject ..CovidDeaths
where continent is  not null
group by continent 
order by TotalDeathCount desc 

-- showing continent with highest death count per population 
select Location  ,MAX(cast(total_deaths as bigint)) as TotalDeathCount
from PortfolioProject ..CovidDeaths
where continent is  null
group by Location 
order by TotalDeathCount desc 

--Global numbers
SELECT
    
    SUM(new_cases) AS cases,
    SUM(CAST(new_deaths AS int)) AS deaths,
    SUM(CAST(new_deaths AS float))
        / NULLIF(SUM(new_cases),0) * 100 AS deathpercent
FROM CovidDeaths
WHERE continent IS NOT NULL;

--total population vs vactionation
WITH PopVsVac AS
(
    SELECT
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CONVERT(bigint,vac.new_vaccinations))
        OVER (
            PARTITION BY dea.Location
            ORDER BY dea.Date
        ) AS RollingPeopleVaccinated
    FROM PortfolioProject..CovidDeaths dea
    JOIN PortfolioProject..CovidVaccinations vac
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT *,
       (RollingPeopleVaccinated/population)*100 AS PercentVaccinated
FROM PopVsVac
ORDER BY location, date;

--Temp Table
-- Using CTE to perform Calculation on Partition By in previous query

WITH PopvsVac AS
(
    SELECT
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CONVERT(bigint, vac.new_vaccinations))
        OVER (
            PARTITION BY dea.location
            ORDER BY dea.date
        ) AS RollingPeopleVaccinated
    FROM PortfolioProject..CovidDeaths dea
    JOIN PortfolioProject..CovidVaccinations vac
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT *,
       (RollingPeopleVaccinated * 100.0 / Population) AS PercentVaccinated
FROM PopvsVac
ORDER BY Location, Date;

-- Creating View to store data for later visualizations

Create View PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null 

