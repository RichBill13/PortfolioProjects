select location, date, total_cases, new_cases, total_deaths, population
from CovidDeaths
order by 1,2

--Looking at Total Cases vs Total Deaths
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from CovidDeaths
where location like '%kingdom%'
order by 1,2

--Looking at the total cases vs population
--show what percentage of population got covid
select location, date, population, total_cases, (CAST (total_cases AS float)/ CAST (population AS float))*100 as PopulationInfectedPercentage
from CovidDeaths
--where location like '%State%'
order by 1,2


--Looking at countries with heighest infection rate compared to population
select location,  population, MAX(total_cases), (CAST (MAX (total_cases) AS float)/ CAST (population AS float))*100 as PopulationInfectedPercentage
from CovidDeaths
--where location like '%State%'
Group by location,  population
order by PopulationInfectedPercentage desc


--showing the countries with highest death count per population
select location, MAX(Total_deaths) as TotalDeathcount 
from CovidDeaths
--where location like '%State%'
where continent is not null
Group by location
order by TotalDeathcount desc


---Let's break things down by continent
select continent, MAX(cast(Total_deaths as int )) as TotalDeathcount 
from CovidDeaths
--where location like '%State%'
where continent is not null
Group by continent
order by TotalDeathcount desc

---showing continents with the highest death count per populations
select continent, MAX(cast(Total_deaths as int )) as TotalDeathcount 
from CovidDeaths
--where location like '%State%'
where continent is not null
Group by continent
order by TotalDeathcount desc

--GLOBAL NUMBERS
select  SUM(new_cases) as Total_Cases, SUM(new_deaths) as Total_Deaths, SUM(new_deaths)/SUM(new_cases)*100 as DeathPercentage
from CovidDeaths
--where location like '%kingdom%'
where continent is not null
--group by date
order by 1,2


--Looking at total population vs vaccination

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) OVER (PARTITION by dea.location order by dea.location, dea.date)
From covidVaccinations vac
join CovidDeaths dea
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3


---use CTE
WITH PopvsVac(continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) OVER (PARTITION by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
From covidVaccinations vac
join CovidDeaths dea
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
select *, (RollingPeopleVaccinated/population)*100
From PopvsVac


---TEMP TABLE
DROP TABLE IF EXISTS #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
Continent nvarchar(255),
location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)


INSERT INTO #PercentPopulationVaccinated	
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) OVER (PARTITION by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
From covidVaccinations vac
join CovidDeaths dea
	on dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null
--order by 2,3

select *, (RollingPeopleVaccinated/population)*100
From #PercentPopulationVaccinated



---Creating view to store data for later visualization

CREATE VIEW PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) OVER (PARTITION by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
From covidVaccinations vac
join CovidDeaths dea
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3